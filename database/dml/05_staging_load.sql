-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- Script     : 05_staging_load.sql
-- ============================================================
-- Copy data/raw/query.csv to the Oracle server first. Never edit the raw file.
-- As a privileged DBA, create or replace the directory to the server-side folder:
-- Windows example: 'C:\u01\data'
-- Linux example  : '/u01/data'
-- CREATE OR REPLACE DIRECTORY usgs_raw_dir AS 'C:\u01\data';
CREATE OR REPLACE DIRECTORY usgs_raw_dir AS 'C:\u01\data';
TRUNCATE TABLE event_staging;

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE usgs_external';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE usgs_external (
  time_text VARCHAR2(100), latitude_text VARCHAR2(100), longitude_text VARCHAR2(100),
  depth_text VARCHAR2(100), mag_text VARCHAR2(100), magtype_text VARCHAR2(100),
  nst_text VARCHAR2(100), gap_text VARCHAR2(100), dmin_text VARCHAR2(100), rms_text VARCHAR2(100),
  net_text VARCHAR2(100), id_text VARCHAR2(100), updated_text VARCHAR2(100), place_text VARCHAR2(400),
  type_text VARCHAR2(100), horizontal_text VARCHAR2(100), deptherror_text VARCHAR2(100),
  magerror_text VARCHAR2(100), magnst_text VARCHAR2(100), status_text VARCHAR2(100),
  location_text VARCHAR2(100), magsource_text VARCHAR2(100)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER DEFAULT DIRECTORY usgs_raw_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    SKIP 1
    BADFILE usgs_raw_dir:'query.bad'
    LOGFILE usgs_raw_dir:'query.log'
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  )
  LOCATION ('query.csv')
) REJECT LIMIT UNLIMITED;

INSERT INTO event_staging
 (usgs_event_id,event_time,latitude,longitude,depth_km,magnitude,mag_type,place_text)
SELECT id_text,time_text,latitude_text,longitude_text,depth_text,mag_text,
       LOWER(magtype_text),place_text
FROM usgs_external;
COMMIT;
SELECT COUNT(*) AS staged_rows FROM event_staging;
