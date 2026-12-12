-- ============================================================
-- Phase VII: trusted scheduled ingestion and escalation
-- Run as ISRAEL_ADMIN after the Phase VI package and triggers.
-- ============================================================
SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE seismo_scheduler_pkg AUTHID DEFINER IS
  PROCEDURE run_ingestion;
  PROCEDURE run_escalation;
END seismo_scheduler_pkg;
/

BEGIN
  EXECUTE IMMEDIATE
    'CREATE CONTEXT seismowatch_scheduler_ctx USING seismo_scheduler_pkg';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -44303 THEN
      RAISE;
    END IF;
END;
/

CREATE OR REPLACE PACKAGE BODY seismo_scheduler_pkg IS
  PROCEDURE enter_automation_context IS
  BEGIN
    DBMS_SESSION.SET_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION', 'Y');
  END enter_automation_context;

  PROCEDURE leave_automation_context IS
  BEGIN
    DBMS_SESSION.SET_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION', 'N');
  END leave_automation_context;

  PROCEDURE run_ingestion IS
    v_processed NUMBER;
    v_alerts_created NUMBER;
    v_rejected NUMBER;
  BEGIN
    enter_automation_context;
    BEGIN
      seismo_pkg.process_pending_events(v_processed, v_alerts_created, v_rejected);
      COMMIT;
      leave_automation_context;
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        leave_automation_context;
        RAISE;
    END;

    DBMS_OUTPUT.PUT_LINE(
      'Ingestion complete: ' || v_processed || ' processed, ' ||
      v_alerts_created || ' alerts created, ' || v_rejected || ' rejected.');
  END run_ingestion;

  PROCEDURE run_escalation IS
    v_updated NUMBER;
  BEGIN
    enter_automation_context;
    BEGIN
      seismo_pkg.escalate_old_alerts(24, v_updated);
      COMMIT;
      leave_automation_context;
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        leave_automation_context;
        RAISE;
    END;

    DBMS_OUTPUT.PUT_LINE('Escalation complete: ' || v_updated || ' unanswered alerts moved to IN_PROGRESS.');
  END run_escalation;
END seismo_scheduler_pkg;
/

CREATE OR REPLACE FUNCTION action_is_allowed(
  p_action_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN VARCHAR2 IS
  v_holiday NUMBER;
BEGIN
  IF SYS_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION') = 'Y' THEN
    RETURN 'ALLOWED';
  END IF;

  SELECT COUNT(*)
    INTO v_holiday
    FROM holidays
   WHERE holiday_date = TRUNC(p_action_date);

  IF v_holiday > 0 THEN
    RETURN 'DENIED';
  END IF;

  IF TO_CHAR(p_action_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') IN ('SAT', 'SUN') THEN
    RETURN 'ALLOWED';
  END IF;

  RETURN 'DENIED';
END action_is_allowed;
/

CREATE OR REPLACE TRIGGER trg_seismic_event_control
FOR INSERT OR UPDATE OR DELETE ON seismic_event
COMPOUND TRIGGER
  BEFORE EACH ROW IS
    v_result VARCHAR2(10);
    v_operation VARCHAR2(10);
    v_message VARCHAR2(100);
  BEGIN
    v_result := action_is_allowed(TRUNC(SYSDATE));
    v_operation := CASE WHEN INSERTING THEN 'INSERT'
                        WHEN UPDATING THEN 'UPDATE'
                        ELSE 'DELETE' END;
    IF v_result = 'DENIED' THEN
      security_audit_pkg.log_attempt(
        'SEISMIC_EVENT', v_operation, 'DENIED',
        'Weekday or public-holiday action denied');
      RAISE_APPLICATION_ERROR(
        -20010,
        'Employees cannot insert, update or delete on weekdays or public holidays.');
    END IF;

    v_message := CASE
      WHEN SYS_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION') = 'Y'
      THEN 'Trusted scheduled automation'
      ELSE 'Action allowed on a weekend'
    END;
    security_audit_pkg.log_attempt('SEISMIC_EVENT', v_operation, 'ALLOWED', v_message);
  END BEFORE EACH ROW;
END trg_seismic_event_control;
/

CREATE OR REPLACE TRIGGER trg_alert_control
BEFORE INSERT OR UPDATE OR DELETE ON alert
FOR EACH ROW
DECLARE
  v_result VARCHAR2(10);
  v_operation VARCHAR2(10);
  v_message VARCHAR2(100);
BEGIN
  v_result := action_is_allowed(TRUNC(SYSDATE));
  v_operation := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
  IF v_result = 'DENIED' THEN
    security_audit_pkg.log_attempt(
      'ALERT', v_operation, 'DENIED',
      'Weekday or public-holiday action denied');
    RAISE_APPLICATION_ERROR(
      -20011,
      'ALERT changes are denied on weekdays and public holidays.');
  END IF;

  v_message := CASE
    WHEN SYS_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION') = 'Y'
    THEN 'Trusted scheduled automation'
    ELSE 'Action allowed on a weekend'
  END;
  security_audit_pkg.log_attempt('ALERT', v_operation, 'ALLOWED', v_message);
END;
/

CREATE OR REPLACE TRIGGER trg_response_action_control
BEFORE INSERT OR UPDATE OR DELETE ON response_action
FOR EACH ROW
DECLARE
  v_result VARCHAR2(10);
  v_operation VARCHAR2(10);
  v_message VARCHAR2(100);
BEGIN
  v_result := action_is_allowed(TRUNC(SYSDATE));
  v_operation := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
  IF v_result = 'DENIED' THEN
    security_audit_pkg.log_attempt(
      'RESPONSE_ACTION', v_operation, 'DENIED',
      'Weekday or public-holiday action denied');
    RAISE_APPLICATION_ERROR(
      -20012,
      'Response-action changes are denied on weekdays and public holidays.');
  END IF;

  v_message := CASE
    WHEN SYS_CONTEXT('SEISMOWATCH_SCHEDULER_CTX', 'AUTOMATION') = 'Y'
    THEN 'Trusted scheduled automation'
    ELSE 'Action allowed on a weekend'
  END;
  security_audit_pkg.log_attempt('RESPONSE_ACTION', v_operation, 'ALLOWED', v_message);
END;
/

DECLARE
  v_job_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_job_count
    FROM user_scheduler_jobs
   WHERE job_name = 'JOB_SEISMOWATCH_INGEST';

  IF v_job_count > 0 THEN
    DBMS_SCHEDULER.DROP_JOB('JOB_SEISMOWATCH_INGEST');
  END IF;

  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_SEISMOWATCH_INGEST',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'SEISMO_SCHEDULER_PKG.RUN_INGESTION',
    start_date      => SYSTIMESTAMP + INTERVAL '2' MINUTE,
    repeat_interval => 'FREQ=HOURLY;INTERVAL=1',
    enabled         => TRUE,
    auto_drop       => FALSE,
    comments        => 'Processes WAITING EVENT_STAGING rows every hour.');

  SELECT COUNT(*) INTO v_job_count
    FROM user_scheduler_jobs
   WHERE job_name = 'JOB_SEISMOWATCH_ESCALATE';

  IF v_job_count > 0 THEN
    DBMS_SCHEDULER.DROP_JOB('JOB_SEISMOWATCH_ESCALATE');
  END IF;

  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_SEISMOWATCH_ESCALATE',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'SEISMO_SCHEDULER_PKG.RUN_ESCALATION',
    start_date      => TRUNC(SYSTIMESTAMP) + INTERVAL '1' DAY + INTERVAL '2' HOUR,
    repeat_interval => 'FREQ=DAILY;BYHOUR=2;BYMINUTE=0;BYSECOND=0',
    enabled         => TRUE,
    auto_drop       => FALSE,
    comments        => 'Escalates unanswered alerts older than 24 hours daily.');
END;
/

SELECT job_name, enabled, state, repeat_interval
  FROM user_scheduler_jobs
 WHERE job_name IN ('JOB_SEISMOWATCH_INGEST', 'JOB_SEISMOWATCH_ESCALATE')
 ORDER BY job_name;
