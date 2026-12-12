-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- Script     : 01_seismo_pkg.sql
-- ============================================================
CREATE OR REPLACE PACKAGE seismo_pkg AUTHID CURRENT_USER IS
  e_invalid_magnitude EXCEPTION;
  e_duplicate_event EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_magnitude, -20001);
  PRAGMA EXCEPTION_INIT(e_duplicate_event, -20002);

  PROCEDURE register_event(p_staging_id IN NUMBER, p_event_id OUT NUMBER);
  PROCEDURE process_pending_events(p_processed OUT NUMBER, p_alerts_created OUT NUMBER,
                                   p_rejected OUT NUMBER);
  PROCEDURE simulate_event(p_usgs_event_id IN VARCHAR2, p_staging_id OUT NUMBER);
  PROCEDURE close_alert(p_alert_id IN NUMBER, p_closed_at IN OUT TIMESTAMP);
  PROCEDURE escalate_old_alerts(p_min_hours IN NUMBER, p_updated OUT NUMBER);
  PROCEDURE record_response(p_alert_id IN NUMBER, p_responder_id IN NUMBER,
                           p_action_type IN VARCHAR2, p_notes IN VARCHAR2 DEFAULT NULL);

  FUNCTION classify_alert(p_magnitude IN NUMBER, p_depth_km IN NUMBER,
                          p_distance_km IN NUMBER) RETURN VARCHAR2;
  FUNCTION nearest_place(p_event_id IN NUMBER) RETURN VARCHAR2;
  FUNCTION event_is_duplicate(p_usgs_event_id IN VARCHAR2) RETURN BOOLEAN;
  FUNCTION open_alert_count RETURN NUMBER;
END seismo_pkg;
/

CREATE OR REPLACE PACKAGE BODY seismo_pkg IS

  PROCEDURE register_event(p_staging_id IN NUMBER, p_event_id OUT NUMBER) IS
    v_event event_staging%ROWTYPE;
    v_zone_id zone.zone_id%TYPE;
  BEGIN
    p_event_id := NULL;
    SELECT * INTO v_event FROM event_staging WHERE staging_id = p_staging_id;

    IF NOT event_is_duplicate(v_event.usgs_event_id) THEN
      IF TO_NUMBER(v_event.magnitude) NOT BETWEEN 0 AND 10 THEN
        RAISE e_invalid_magnitude;
      END IF;
      SELECT zone_id INTO v_zone_id FROM zone
       WHERE country_code = CASE UPPER(TRIM(REGEXP_SUBSTR(v_event.place_text, '[^,]+$')))
          WHEN 'DEMOCRATIC REPUBLIC OF THE CONGO' THEN 'CD'
          WHEN 'RWANDA' THEN 'RW' WHEN 'BURUNDI' THEN 'BI'
          WHEN 'UGANDA' THEN 'UG' WHEN 'TANZANIA' THEN 'TZ' ELSE 'XX' END;

      INSERT INTO seismic_event
        (usgs_event_id, zone_id, event_time, latitude, longitude, depth_km, magnitude, mag_type, place_text)
      VALUES
        (v_event.usgs_event_id, v_zone_id,
         TO_TIMESTAMP(REPLACE(REPLACE(v_event.event_time,'T',' '),'Z',''), 'YYYY-MM-DD HH24:MI:SS.FF3'),
         TO_NUMBER(v_event.latitude), TO_NUMBER(v_event.longitude), TO_NUMBER(v_event.depth_km),
         TO_NUMBER(v_event.magnitude), LOWER(v_event.mag_type), v_event.place_text)
      RETURNING event_id INTO p_event_id;

      UPDATE event_staging SET load_status='LOADED', loaded_at=SYSTIMESTAMP
             , rejection_reason=NULL
       WHERE staging_id=p_staging_id;
    ELSE
      RAISE e_duplicate_event;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20003, 'Staging row or matching zone was not found.');
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE_APPLICATION_ERROR(-20002, 'Duplicate USGS event ID: ' || v_event.usgs_event_id);
    WHEN e_invalid_magnitude THEN
      RAISE_APPLICATION_ERROR(-20001, 'Magnitude must be between 0 and 10.');
    WHEN e_duplicate_event THEN
      RAISE_APPLICATION_ERROR(-20002, 'This USGS event is already registered.');
  END register_event;

  PROCEDURE process_pending_events(p_processed OUT NUMBER, p_alerts_created OUT NUMBER,
                                   p_rejected OUT NUMBER) IS
    CURSOR c_pending IS
      SELECT staging_id
        FROM event_staging
       WHERE load_status = 'WAITING'
       ORDER BY staging_id
       FOR UPDATE SKIP LOCKED;
    v_event_id seismic_event.event_id%TYPE;
    v_event seismic_event%ROWTYPE;
    v_place_id monitored_place.place_id%TYPE;
    v_distance_km NUMBER;
    v_level_id alert_level.level_id%TYPE;
    v_error_code NUMBER;
    v_error_message VARCHAR2(400);
  BEGIN
    p_processed := 0;
    p_alerts_created := 0;
    p_rejected := 0;

    FOR r IN c_pending LOOP
      SAVEPOINT one_staging_event;
      BEGIN
        register_event(r.staging_id, v_event_id);
        SELECT * INTO v_event
          FROM seismic_event
         WHERE event_id = v_event_id;

        SELECT place_id, distance_km
          INTO v_place_id, v_distance_km
          FROM (
            SELECT p.place_id,
                   6371 * ACOS(LEAST(1, GREATEST(-1,
                     SIN(v_event.latitude * 0.017453292519943) * SIN(p.latitude * 0.017453292519943)
                     + COS(v_event.latitude * 0.017453292519943) * COS(p.latitude * 0.017453292519943)
                     * COS((v_event.longitude - p.longitude) * 0.017453292519943)
                   ))) AS distance_km
              FROM monitored_place p
             ORDER BY distance_km, p.place_id
          )
         WHERE ROWNUM = 1;

        v_level_id := NULL;
        BEGIN
          SELECT level_id
            INTO v_level_id
            FROM (
              SELECT ar.level_id
                FROM alert_rule ar
                JOIN alert_level al ON al.level_id = ar.level_id
               WHERE v_event.magnitude BETWEEN ar.min_magnitude AND ar.max_magnitude
                 AND v_event.depth_km <= ar.max_depth_km
                 AND v_distance_km <= ar.max_distance_km
               ORDER BY al.severity_rank DESC, ar.rule_id
            )
           WHERE ROWNUM = 1;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_level_id := NULL;
        END;

        IF v_level_id IS NOT NULL THEN
          INSERT INTO alert
            (event_id, level_id, nearest_place_id, distance_km, status, created_at)
          VALUES
            (v_event_id, v_level_id, v_place_id, ROUND(v_distance_km, 1),
             'OPEN', SYSTIMESTAMP);
          p_alerts_created := p_alerts_created + 1;
        END IF;

        p_processed := p_processed + 1;
      EXCEPTION
        WHEN OTHERS THEN
          v_error_code := SQLCODE;
          v_error_message := SUBSTR(SQLERRM, 1, 400);
          IF v_error_code IN (-20001, -20002, -20003, -1722, -6502,
                              -1830, -1839, -1841, -1843, -1861,
                              -2290, -1400) THEN
            ROLLBACK TO one_staging_event;
            UPDATE event_staging
               SET load_status = 'REJECTED',
                   rejection_reason = v_error_message,
                   loaded_at = SYSTIMESTAMP
             WHERE staging_id = r.staging_id;
            p_rejected := p_rejected + 1;
          ELSE
            RAISE;
          END IF;
      END;
    END LOOP;
  END process_pending_events;

  PROCEDURE simulate_event(p_usgs_event_id IN VARCHAR2, p_staging_id OUT NUMBER) IS
    v_event seismic_event%ROWTYPE;
    v_simulated_id event_staging.usgs_event_id%TYPE;
    v_existing_count NUMBER;
    v_sequence PLS_INTEGER := 1;
  BEGIN
    SELECT * INTO v_event
      FROM seismic_event
     WHERE usgs_event_id = p_usgs_event_id;

    LOOP
      v_simulated_id := 'SIM-' || TO_CHAR(v_event.event_id) || '-' ||
                        TO_CHAR(v_sequence, 'FM0000');
      SELECT COUNT(*)
        INTO v_existing_count
        FROM event_staging
       WHERE usgs_event_id = v_simulated_id;

      EXIT WHEN v_existing_count = 0 AND NOT event_is_duplicate(v_simulated_id);
      v_sequence := v_sequence + 1;
      IF v_sequence > 9999 THEN
        RAISE_APPLICATION_ERROR(-20008, 'No available replay ID remains for this event.');
      END IF;
    END LOOP;

    INSERT INTO event_staging
      (usgs_event_id, event_time, latitude, longitude, depth_km, magnitude,
       mag_type, place_text, load_status)
    VALUES
      (v_simulated_id,
       TO_CHAR(v_event.event_time, 'YYYY-MM-DD HH24:MI:SS.FF3'),
       TO_CHAR(v_event.latitude, 'FM990D999999', 'NLS_NUMERIC_CHARACTERS=''.,'''),
       TO_CHAR(v_event.longitude, 'FM990D999999', 'NLS_NUMERIC_CHARACTERS=''.,'''),
       TO_CHAR(v_event.depth_km, 'FM999990D999', 'NLS_NUMERIC_CHARACTERS=''.,'''),
       TO_CHAR(v_event.magnitude, 'FM990D9', 'NLS_NUMERIC_CHARACTERS=''.,'''),
       v_event.mag_type, v_event.place_text, 'WAITING')
    RETURNING staging_id INTO p_staging_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20007, 'The requested source event was not found.');
  END simulate_event;

  PROCEDURE close_alert(p_alert_id IN NUMBER, p_closed_at IN OUT TIMESTAMP) IS
    v_action_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_action_count
      FROM response_action WHERE alert_id=p_alert_id;
    IF v_action_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20004, 'An alert needs at least one response action before it can close.');
    END IF;
    p_closed_at := SYSTIMESTAMP;
    UPDATE alert SET status='CLOSED', closed_at=p_closed_at WHERE alert_id=p_alert_id;
    IF SQL%ROWCOUNT <> 1 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Alert ID ' || p_alert_id || ' was not found.');
    END IF;
  END close_alert;

  PROCEDURE escalate_old_alerts(p_min_hours IN NUMBER, p_updated OUT NUMBER) IS
    CURSOR c_old IS
      SELECT a.alert_id
        FROM alert a
       WHERE a.status IN ('OPEN','ACKNOWLEDGED')
         AND a.created_at <= SYSTIMESTAMP - NUMTODSINTERVAL(p_min_hours,'HOUR')
         AND NOT EXISTS (
               SELECT 1
                 FROM response_action ra
                WHERE ra.alert_id = a.alert_id
             )
       FOR UPDATE OF a.status;
    TYPE t_ids IS TABLE OF alert.alert_id%TYPE;
    v_ids t_ids;
  BEGIN
    IF p_min_hours <= 0 THEN
      RAISE_APPLICATION_ERROR(-20006, 'Minimum hours must be greater than zero.');
    END IF;
    OPEN c_old;
    FETCH c_old BULK COLLECT INTO v_ids;
    CLOSE c_old;
    FORALL i IN 1 .. v_ids.COUNT
      UPDATE alert SET status='IN_PROGRESS' WHERE alert_id=v_ids(i);
    p_updated := v_ids.COUNT;
  END escalate_old_alerts;

  PROCEDURE record_response(p_alert_id IN NUMBER, p_responder_id IN NUMBER,
                            p_action_type IN VARCHAR2, p_notes IN VARCHAR2 DEFAULT NULL) IS
  BEGIN
    INSERT INTO response_action(alert_id,responder_id,action_type,notes)
    VALUES(p_alert_id,p_responder_id,p_action_type,p_notes);
  END record_response;

  FUNCTION classify_alert(p_magnitude IN NUMBER, p_depth_km IN NUMBER,
                          p_distance_km IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    FOR r IN (SELECT level_name,min_magnitude,max_magnitude,max_depth_km,max_distance_km FROM alert_rule ar JOIN alert_level l ON l.level_id=ar.level_id ORDER BY severity_rank DESC) LOOP
      IF p_magnitude BETWEEN r.min_magnitude AND r.max_magnitude
         AND p_depth_km <= r.max_depth_km AND p_distance_km <= r.max_distance_km THEN
        RETURN r.level_name;
      END IF;
    END LOOP;
    RETURN 'Green';
  END classify_alert;

  FUNCTION nearest_place(p_event_id IN NUMBER) RETURN VARCHAR2 IS
    v_name monitored_place.place_name%TYPE;
  BEGIN
    SELECT p.place_name INTO v_name
    FROM alert a JOIN monitored_place p ON p.place_id=a.nearest_place_id
    WHERE a.event_id=p_event_id AND ROWNUM=1;
    RETURN v_name;
  EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 'No alert place';
  END nearest_place;

  FUNCTION event_is_duplicate(p_usgs_event_id IN VARCHAR2) RETURN BOOLEAN IS
    v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count
      FROM seismic_event WHERE usgs_event_id=p_usgs_event_id;
    RETURN v_count > 0;
  END event_is_duplicate;

  FUNCTION open_alert_count RETURN NUMBER IS v_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM alert WHERE status IN ('OPEN','ACKNOWLEDGED','IN_PROGRESS');
    RETURN v_count;
  END open_alert_count;
END seismo_pkg;
/
