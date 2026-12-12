-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
SELECT z.zone_name,COUNT(*) event_count,MAX(e.magnitude) max_magnitude
FROM seismic_event e JOIN zone z ON z.zone_id=e.zone_id
GROUP BY z.zone_name ORDER BY event_count DESC;

SELECT e.usgs_event_id,e.magnitude,e.event_time,a.status,p.place_name
FROM seismic_event e JOIN alert a ON a.event_id=e.event_id
LEFT JOIN monitored_place p ON p.place_id=a.nearest_place_id
WHERE e.magnitude > (SELECT AVG(magnitude) FROM seismic_event)
ORDER BY e.magnitude DESC FETCH FIRST 25 ROWS ONLY;

SELECT l.level_name,COUNT(*) alert_count
FROM alert a JOIN alert_level l ON l.level_id=a.level_id
WHERE a.alert_id IN (SELECT alert_id FROM response_action)
GROUP BY l.level_name;
