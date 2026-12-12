-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
-- Normal function input
SELECT seismo_pkg.classify_alert(5.8,20,50) AS expected_red FROM dual;
SELECT seismo_pkg.open_alert_count AS open_count FROM dual;

-- Edge boundary
SELECT seismo_pkg.classify_alert(10,800,300) AS boundary_result FROM dual;

-- Invalid escalation hours (rejected)
DECLARE v_updated NUMBER;
BEGIN seismo_pkg.escalate_old_alerts(-1,v_updated); END;
/

-- SQL injection attempt: bind-variable lookup, not dynamic SQL
VARIABLE p_value VARCHAR2(100);
BEGIN :p_value := 'usp0004e9r'' OR 1=1 --'; END;
/
SELECT COUNT(*) AS injection_result FROM seismic_event WHERE usgs_event_id=:p_value;

-- Security weekend and holiday tests
SELECT action_is_allowed(DATE '2026-12-12') AS weekend_test FROM dual;
SELECT action_is_allowed(DATE '2026-12-25') AS holiday_test FROM dual;

-- Transaction rollback proof
SAVEPOINT before_pkg_test;
BEGIN
  seismo_pkg.record_response(-999,1,'OTHER','rollback test');
END;
/
ROLLBACK TO before_pkg_test;
