-- SQL*Plus demonstration: clone an alerted historical event into staging,
-- then run the same ingestion procedure used by the hourly scheduler job.
SET SERVEROUTPUT ON
VARIABLE source_event_id VARCHAR2(30)
VARIABLE replay_staging_id NUMBER

BEGIN
  SELECT usgs_event_id
    INTO :source_event_id
    FROM (
      SELECT e.usgs_event_id
        FROM seismic_event e
        JOIN alert a ON a.event_id = e.event_id
       ORDER BY e.magnitude DESC, e.event_time DESC
    )
   WHERE ROWNUM = 1;
END;
/

BEGIN
  seismo_pkg.simulate_event(:source_event_id, :replay_staging_id);
  DBMS_OUTPUT.PUT_LINE(
    'Created replay staging row ' || :replay_staging_id ||
    ' from source event ' || :source_event_id);
END;
/

BEGIN
  seismo_scheduler_pkg.run_ingestion;
END;
/

SELECT s.staging_id, s.usgs_event_id, s.load_status, s.rejection_reason,
       e.event_id, a.alert_id, a.status AS alert_status
  FROM event_staging s
  LEFT JOIN seismic_event e ON e.usgs_event_id = s.usgs_event_id
  LEFT JOIN alert a ON a.event_id = e.event_id
 WHERE s.staging_id = :replay_staging_id;
