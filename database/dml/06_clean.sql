-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase IV)
-- Script     : 06_clean.sql
-- Run as     : israel_admin, connected to your PDB
-- ============================================================

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

DECLARE
  n NUMBER;
BEGIN
  -- Step 1: trim spaces in every text column
  UPDATE event_staging SET
         usgs_event_id = TRIM(usgs_event_id), event_time = TRIM(event_time),
         latitude = TRIM(latitude), longitude = TRIM(longitude), depth_km = TRIM(depth_km),
         magnitude = TRIM(magnitude), mag_type = TRIM(mag_type), place_text = TRIM(place_text)
  WHERE  usgs_event_id <> TRIM(usgs_event_id) OR event_time <> TRIM(event_time)
      OR latitude <> TRIM(latitude) OR longitude <> TRIM(longitude) OR depth_km <> TRIM(depth_km)
      OR magnitude <> TRIM(magnitude) OR mag_type <> TRIM(mag_type) OR place_text <> TRIM(place_text);
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 1 trim spaces            : ' || n || ' rows changed');

  -- Step 2: make magnitude type lower-case (matches ck_seismic_event_mag_type)
  UPDATE event_staging SET mag_type = LOWER(mag_type) WHERE mag_type <> LOWER(mag_type);
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 2 lower-case mag_type    : ' || n || ' rows changed');

  -- Step 3: turn ISO time text 2008-02-03T07:34:12.180Z into 2008-02-03 07:34:12.180
  UPDATE event_staging SET event_time = REPLACE(REPLACE(event_time,'T',' '),'Z','')
  WHERE  event_time LIKE '%T%Z';
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 3 reformat event_time   : ' || n || ' rows changed');

  -- Step 4: reject rows whose numbers or time cannot be converted
  UPDATE event_staging
     SET load_status = 'REJECTED',
         rejection_reason = 'Invalid numeric or timestamp conversion'
  WHERE  load_status = 'WAITING'
  AND   (VALIDATE_CONVERSION(latitude  AS NUMBER) = 0 OR VALIDATE_CONVERSION(longitude AS NUMBER) = 0
      OR VALIDATE_CONVERSION(depth_km  AS NUMBER) = 0 OR VALIDATE_CONVERSION(magnitude AS NUMBER) = 0
      OR VALIDATE_CONVERSION(event_time AS TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS.FF3') = 0);
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 4 reject bad conversions: ' || n || ' rows rejected');

  -- Step 5: remove duplicate events, keep the first staged row
  DELETE FROM event_staging s
  WHERE  s.staging_id > (SELECT MIN(x.staging_id) FROM event_staging x WHERE x.usgs_event_id = s.usgs_event_id);
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 5 remove duplicates     : ' || n || ' rows deleted');
  COMMIT;
END;
/

-- Step 6 (check only): magnitude types are different scales (mb, mww, mwc...), not spelling variants,
-- so nothing is merged. The list below is the evidence.
SELECT mag_type, COUNT(*) AS rows_count FROM event_staging GROUP BY mag_type ORDER BY rows_count DESC;
SELECT load_status, COUNT(*) FROM event_staging GROUP BY load_status;
