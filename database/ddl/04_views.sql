-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase IV)
-- Script     : 04_views.sql
-- Run as     : israel_admin, connected to your PDB
-- ============================================================

-- 1. Reporting view: one readable row per alert (joins 5 tables)
CREATE OR REPLACE VIEW vw_alert_report AS
SELECT a.alert_id, e.usgs_event_id, e.event_time, e.magnitude, e.depth_km,
       z.zone_name, l.level_name, p.place_name AS nearest_place, a.distance_km,
       a.status, a.created_at, a.closed_at
FROM   alert a
JOIN   seismic_event e ON e.event_id = a.event_id
JOIN   zone z          ON z.zone_id  = e.zone_id
JOIN   alert_level l   ON l.level_id = a.level_id
LEFT JOIN monitored_place p ON p.place_id = a.nearest_place_id;

-- 2. Summary view: alerts per year and level (GROUP BY)
CREATE OR REPLACE VIEW vw_alerts_per_year_level AS
SELECT EXTRACT(YEAR FROM e.event_time) AS event_year,
       l.level_name, l.severity_rank,
       COUNT(*)                  AS alert_count,
       ROUND(AVG(e.magnitude),2) AS avg_magnitude,
       MAX(e.magnitude)          AS max_magnitude,
       ROUND(AVG(a.distance_km),1) AS avg_distance_km
FROM   alert a
JOIN   seismic_event e ON e.event_id = a.event_id
JOIN   alert_level l   ON l.level_id = a.level_id
GROUP  BY EXTRACT(YEAR FROM e.event_time), l.level_name, l.severity_rank;

-- 3. Protected view WITH READ ONLY: a safe catalogue for people who may look but never change events
CREATE OR REPLACE VIEW vw_event_catalogue AS
SELECT e.event_id, e.usgs_event_id, e.event_time, e.latitude, e.longitude,
       e.depth_km, e.magnitude, e.mag_type, e.place_text, z.zone_name
FROM   seismic_event e JOIN zone z ON z.zone_id = e.zone_id
WITH READ ONLY;

-- 4. Protected view WITH CHECK OPTION: only rows that stay OPEN can be inserted or updated through it
CREATE OR REPLACE VIEW vw_open_alerts AS
SELECT alert_id, event_id, level_id, nearest_place_id, distance_km, status, created_at
FROM   alert WHERE status = 'OPEN'
WITH CHECK OPTION CONSTRAINT ck_vw_open_alerts;

-- Query each view (include the output in your screenshots)
SELECT * FROM vw_alert_report ORDER BY event_time DESC FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_alerts_per_year_level ORDER BY event_year, severity_rank;
SELECT * FROM vw_event_catalogue WHERE magnitude >= 5.5 ORDER BY magnitude DESC;
SELECT COUNT(*) AS open_alerts FROM vw_open_alerts;
