-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase III)
-- Script     : 01_create_pdb.sql  (run as SYSDBA in CDB$ROOT)
-- ============================================================
-- Replace g with your group letter everywhere. Name rule: lowercase, digits,
-- underscores, starts with a letter, 30 characters or fewer.
-- b_20251ima127_israel_seismo_db = 30 characters and starts with a letter.

SHOW CON_NAME;   -- must say CDB$ROOT

-- The statement needs a PDB admin user; it is only a technical account.
-- Your real admin user (israel_admin) is created in 02_create_user.sql.

-- Option A: the server uses Oracle Managed Files (db_create_file_dest is set)
CREATE PLUGGABLE DATABASE b_20251ima127_israel_seismo_db
  ADMIN USER pdb_owner IDENTIFIED BY "<temporary_password>";

-- Option B: no OMF. Comment out option A and use your own folders:
-- CREATE PLUGGABLE DATABASE b_20251ima127_israel_seismo_db
--   ADMIN USER pdb_owner IDENTIFIED BY "<temporary_password>"
--   FILE_NAME_CONVERT = ('/pdbseed/', '/b_20251ima127_israel_seismo_db/');

ALTER PLUGGABLE DATABASE b_20251ima127_israel_seismo_db OPEN;

-- Save the state so the PDB opens automatically after a CDB restart
ALTER PLUGGABLE DATABASE b_20251ima127_israel_seismo_db SAVE STATE;

SELECT name, open_mode FROM v$pdbs;

