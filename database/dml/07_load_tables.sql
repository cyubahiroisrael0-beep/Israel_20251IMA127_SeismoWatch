-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase IV)
-- Script     : 07_load_tables.sql
-- Run as     : israel_admin, connected to your PDB
-- Parent tables first, then child tables. Reference rows are demo data written by the student;
-- check the town coordinates against a map or GeoNames and cite your source in the README.
-- ============================================================

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- 1. ZONE (box values are approximate, events are assigned by country)
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Eastern DR Congo','CD',-4.7,0.7,26.5,30.5);
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Rwanda','RW',-2.9,-1.0,28.8,30.9);
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Burundi','BI',-4.5,-2.3,28.9,30.9);
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Uganda (south-west)','UG',-1.5,0.7,29.5,31.9);
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Tanzania (west)','TZ',-4.7,-3.0,29.2,31.9);
INSERT INTO zone (zone_name, country_code, min_lat, max_lat, min_lon, max_lon) VALUES ('Border and lake regions','XX',-4.7,0.7,26.5,31.9);

-- 2. ALERT_LEVEL
INSERT INTO alert_level (level_name, severity_rank) VALUES ('Green',1);
INSERT INTO alert_level (level_name, severity_rank) VALUES ('Yellow',2);
INSERT INTO alert_level (level_name, severity_rank) VALUES ('Orange',3);
INSERT INTO alert_level (level_name, severity_rank) VALUES ('Red',4);

-- 3. RESPONDER (demo names, no personal data)
INSERT INTO responder (responder_name, organization, role_title) VALUES ('Duty Officer 1','SeismoWatch Kivu (demo)','Duty officer');
INSERT INTO responder (responder_name, organization, role_title) VALUES ('Duty Officer 2','SeismoWatch Kivu (demo)','Duty officer');
INSERT INTO responder (responder_name, organization, role_title) VALUES ('Supervisor 1','SeismoWatch Kivu (demo)','Supervisor');
INSERT INTO responder (responder_name, organization, role_title) VALUES ('Field Team A','SeismoWatch Kivu (demo)','Field team');

-- 4. MONITORED_PLACE
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'CD'),'Goma',-1.679,29.222);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'CD'),'Bukavu',-2.508,28.86);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'CD'),'Butembo',0.133,29.283);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'CD'),'Uvira',-3.376,29.137);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'CD'),'Beni',0.497,29.473);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'RW'),'Rubavu',-1.703,29.256);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'RW'),'Rusizi',-2.484,28.907);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'RW'),'Kigali',-1.944,30.062);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'RW'),'Musanze',-1.499,29.634);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'RW'),'Huye',-2.596,29.739);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'BI'),'Bujumbura',-3.376,29.361);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'BI'),'Rumonge',-3.973,29.438);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'UG'),'Kabale',-1.249,29.99);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'UG'),'Fort Portal',0.671,30.275);
INSERT INTO monitored_place (zone_id, place_name, latitude, longitude) VALUES ((SELECT zone_id FROM zone WHERE country_code = 'UG'),'Kasese',0.183,30.083);

-- 5. ALERT_RULE (project rules for demonstration, not an official warning scale)
INSERT INTO alert_rule (level_id, min_magnitude, max_magnitude, max_depth_km, max_distance_km) VALUES ((SELECT level_id FROM alert_level WHERE level_name = 'Green'),0,4.4,100,150);
INSERT INTO alert_rule (level_id, min_magnitude, max_magnitude, max_depth_km, max_distance_km) VALUES ((SELECT level_id FROM alert_level WHERE level_name = 'Yellow'),4.5,4.9,100,200);
INSERT INTO alert_rule (level_id, min_magnitude, max_magnitude, max_depth_km, max_distance_km) VALUES ((SELECT level_id FROM alert_level WHERE level_name = 'Orange'),5.0,5.4,100,250);
INSERT INTO alert_rule (level_id, min_magnitude, max_magnitude, max_depth_km, max_distance_km) VALUES ((SELECT level_id FROM alert_level WHERE level_name = 'Red'),5.5,10,100,300);

-- 6. SEISMIC_EVENT from clean staging rows; zone comes from the country at the end of place_text
INSERT INTO seismic_event (usgs_event_id, zone_id, event_time, latitude, longitude, depth_km, magnitude, mag_type, place_text)
SELECT s.usgs_event_id, z.zone_id,
       TO_TIMESTAMP(s.event_time, 'YYYY-MM-DD HH24:MI:SS.FF3'),
       TO_NUMBER(s.latitude), TO_NUMBER(s.longitude), TO_NUMBER(s.depth_km), TO_NUMBER(s.magnitude),
       s.mag_type, s.place_text
FROM   event_staging s
JOIN   zone z ON z.country_code =
       CASE UPPER(TRIM(REGEXP_SUBSTR(s.place_text, '[^,]+$')))
            WHEN 'DEMOCRATIC REPUBLIC OF THE CONGO' THEN 'CD'
            WHEN 'RWANDA'   THEN 'RW'
            WHEN 'BURUNDI'  THEN 'BI'
            WHEN 'UGANDA'   THEN 'UG'
            WHEN 'TANZANIA' THEN 'TZ'
            ELSE 'XX' END
WHERE  s.load_status = 'WAITING';

UPDATE event_staging SET load_status = 'LOADED', loaded_at = SYSTIMESTAMP
WHERE  load_status = 'WAITING' AND usgs_event_id IN (SELECT usgs_event_id FROM seismic_event);

-- 7. ALERT: nearest monitored place by great-circle distance, level from ALERT_RULE
INSERT INTO alert (event_id, level_id, nearest_place_id, distance_km, status, created_at)
SELECT n.event_id, r.level_id, n.place_id, ROUND(n.dist, 1), 'OPEN', n.event_time
FROM  (SELECT event_id, place_id, dist, event_time, magnitude, depth_km
       FROM  (SELECT x.*, ROW_NUMBER() OVER (PARTITION BY x.event_id ORDER BY x.dist) AS rn
              FROM  (SELECT e.event_id, p.place_id, e.event_time, e.magnitude, e.depth_km,
                            6371 * ACOS(LEAST(1, GREATEST(-1,
                              SIN(e.latitude*0.017453292519943) * SIN(p.latitude*0.017453292519943)
                            + COS(e.latitude*0.017453292519943) * COS(p.latitude*0.017453292519943)
                              * COS((e.longitude - p.longitude)*0.017453292519943)))) AS dist
                     FROM seismic_event e CROSS JOIN monitored_place p) x)
       WHERE rn = 1) n
JOIN   alert_rule r ON n.magnitude BETWEEN r.min_magnitude AND r.max_magnitude
                   AND n.depth_km <= r.max_depth_km
                   AND n.dist     <= r.max_distance_km;

COMMIT;
SELECT 'zone' AS tbl, COUNT(*) AS rows_count FROM zone UNION ALL SELECT 'alert_level', COUNT(*) FROM alert_level
UNION ALL SELECT 'responder', COUNT(*) FROM responder UNION ALL SELECT 'monitored_place', COUNT(*) FROM monitored_place
UNION ALL SELECT 'alert_rule', COUNT(*) FROM alert_rule UNION ALL SELECT 'seismic_event', COUNT(*) FROM seismic_event
UNION ALL SELECT 'alert', COUNT(*) FROM alert;
