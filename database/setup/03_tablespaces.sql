-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase III)
-- Script     : 03_tablespaces.sql  (run as SYSDBA or israel_admin inside the PDB)
-- ============================================================
ALTER SESSION SET CONTAINER = b_20251ima127_israel_seismo_db;

-- With Oracle Managed Files no file name is needed.
-- Without OMF add: DATAFILE '/your/path/seismo_data01.dbf' (TEMPFILE for temp).
CREATE TABLESPACE seismo_data
  DATAFILE SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE seismo_idx
  DATAFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE seismo_temp
  TEMPFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER israel_admin
  DEFAULT TABLESPACE seismo_data
  TEMPORARY TABLESPACE seismo_temp
  QUOTA UNLIMITED ON seismo_data
  QUOTA UNLIMITED ON seismo_idx;
