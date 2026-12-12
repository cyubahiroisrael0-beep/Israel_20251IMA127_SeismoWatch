-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase III)
-- Script     : 05_verify.sql  (run as israel_admin inside the PDB, then SYSDBA for step 5)
-- ============================================================
-- 0. EM Express HTTPS port: 55xx where xx = last two digits of the student ID
-- (ID ends in 27, so 5527). Run as SYSDBA in the PDB:
-- ALTER SESSION SET CONTAINER = b_20251ima127_israel_seismo_db;
-- EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5527);
-- Then open https://localhost:5527/em and log in as israel_admin.
-- If EM Express is not available, use SQL Developer's DBA panel instead.

SET LINESIZE 200 PAGESIZE 100
COLUMN name FORMAT A32
COLUMN tablespace_name FORMAT A16
COLUMN file_name FORMAT A60

-- 1. Which PDB am I in (screenshot must show this)?
SHOW CON_NAME;
SHOW USER;
SELECT SYSDATE FROM dual;

-- 2. The PDB exists and is open (run as SYSDBA in CDB$ROOT)
-- SELECT name, open_mode FROM v$pdbs;

-- 3. Admin user defaults
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users WHERE username = 'ISRAEL_ADMIN';

-- 4. Tablespaces with size, autoextend and maximum size
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024)    AS size_mb,
       autoextensible,
       ROUND(maxbytes/1024/1024) AS max_mb
FROM   dba_data_files
WHERE  tablespace_name IN ('SEISMO_DATA','SEISMO_IDX')
UNION ALL
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024), autoextensible, ROUND(maxbytes/1024/1024)
FROM   dba_temp_files
WHERE  tablespace_name = 'SEISMO_TEMP';

-- 5. Quotas of the admin user
SELECT tablespace_name, max_bytes FROM dba_ts_quotas
WHERE  username = 'ISRAEL_ADMIN';

-- 6. Archive log mode (database level)
SELECT log_mode FROM v$database;
