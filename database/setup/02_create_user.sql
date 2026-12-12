-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      :B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase III)
-- Script     : 02_create_user.sql  (run as SYSDBA)
-- ============================================================
ALTER SESSION SET CONTAINER = b_20251ima127_israel_seismo_db;
SHOW CON_NAME;

-- Replace this placeholder with a unique, strong password before running.
CREATE USER israel_admin IDENTIFIED BY "REPLACE_WITH_STRONG_PASSWORD";
GRANT DBA TO israel_admin;
GRANT CREATE SESSION TO israel_admin;

-- Prove the connection (SQL*Plus or SQL Developer connection settings):
-- CONNECT israel_admin/<your_password>@//localhost:1521/b_20251ima127_israel_seismo_db
-- SHOW USER;
-- SHOW CON_NAME;
