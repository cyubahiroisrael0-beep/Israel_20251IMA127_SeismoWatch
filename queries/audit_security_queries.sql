-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
SELECT db_user,attempt_time,table_name,operation,result,message
FROM security_action_log
ORDER BY attempt_time DESC;

SELECT result,COUNT(*) attempt_count
FROM security_action_log GROUP BY result;

SELECT db_user,result,COUNT(*) attempt_count
FROM security_action_log GROUP BY db_user,result ORDER BY result,attempt_count DESC;
