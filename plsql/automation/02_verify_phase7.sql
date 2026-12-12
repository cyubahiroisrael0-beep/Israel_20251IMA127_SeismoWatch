-- Verify the Phase VII jobs, recent runs, staging outcomes, and alert statuses.
SET LINESIZE 220 PAGESIZE 100
COLUMN job_name FORMAT A32
COLUMN state FORMAT A14
COLUMN status FORMAT A12
COLUMN additional_info FORMAT A90

SELECT job_name, enabled, state, repeat_interval, next_run_date
  FROM user_scheduler_jobs
 WHERE job_name IN ('JOB_SEISMOWATCH_INGEST', 'JOB_SEISMOWATCH_ESCALATE')
 ORDER BY job_name;

SELECT job_name, status, error#, log_date, run_duration, additional_info
  FROM user_scheduler_job_run_details
 WHERE job_name IN ('JOB_SEISMOWATCH_INGEST', 'JOB_SEISMOWATCH_ESCALATE')
 ORDER BY log_date DESC
 FETCH FIRST 20 ROWS ONLY;

SELECT load_status, COUNT(*) AS row_count
  FROM event_staging
 GROUP BY load_status
 ORDER BY load_status;

SELECT rejection_reason, COUNT(*) AS row_count
  FROM event_staging
 WHERE load_status = 'REJECTED'
 GROUP BY rejection_reason
 ORDER BY row_count DESC;

SELECT status, COUNT(*) AS alert_count
  FROM alert
 GROUP BY status
 ORDER BY status;
