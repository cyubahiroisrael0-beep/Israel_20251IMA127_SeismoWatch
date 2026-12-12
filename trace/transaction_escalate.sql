SET ECHO OFF
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 200
SET SERVEROUTPUT ON

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'SEISMO_ESCALATE';
ALTER SESSION SET SQL_TRACE = TRUE;

DECLARE
  v_updated NUMBER;
BEGIN
  seismo_pkg.escalate_old_alerts(24, v_updated);
  DBMS_OUTPUT.PUT_LINE('Alerts escalated: ' || v_updated);
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Escalation was blocked or failed: ' || SQLERRM);
END;
/

ALTER SESSION SET SQL_TRACE = FALSE;

SELECT value AS trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
