-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase III)
-- Script     : 04_archive_log.sql  (run as SYSDBA in CDB$ROOT)
-- ============================================================
-- 1. Show the current archive log mode
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST;

-- 2. Why a single PDB cannot be switched to ARCHIVELOG
-- Archiving works on the redo log files, and all PDBs in a container
-- database share one set of redo logs and one control file that belong to
-- the CDB. The mode is therefore a property of the whole CDB, so changing
-- it needs SYSDBA and a restart of the whole instance, which would stop
-- every other student's PDB.

-- 3. LOCAL INSTALLATION ONLY. Do NOT run on the shared lab server.
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- SELECT log_mode FROM v$database;
