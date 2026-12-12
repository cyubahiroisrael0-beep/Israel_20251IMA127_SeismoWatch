-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
SELECT 'STAGING' source_name,COUNT(*) row_count FROM event_staging
UNION ALL SELECT 'SEISMIC_EVENT',COUNT(*) FROM seismic_event
UNION ALL SELECT 'ALERT',COUNT(*) FROM alert;

SELECT COUNT(*) orphan_alert_events FROM alert a
WHERE NOT EXISTS (SELECT 1 FROM seismic_event e WHERE e.event_id=a.event_id);

SELECT COUNT(*) orphan_alert_levels FROM alert a
WHERE NOT EXISTS (SELECT 1 FROM alert_level l WHERE l.level_id=a.level_id);

SELECT COUNT(*) orphan_actions FROM response_action r
WHERE NOT EXISTS (SELECT 1 FROM alert a WHERE a.alert_id=r.alert_id)
   OR NOT EXISTS (SELECT 1 FROM responder s WHERE s.responder_id=r.responder_id);

SELECT constraint_name,table_name,status,validated
FROM user_constraints
WHERE table_name IN ('SEISMIC_EVENT','ALERT','RESPONSE_ACTION','ZONE','MONITORED_PLACE')
ORDER BY table_name,constraint_name;

SELECT l.level_name,COUNT(*) alert_count
FROM alert a JOIN alert_level l ON l.level_id=a.level_id
GROUP BY l.level_name ORDER BY alert_count DESC;

SELECT e.usgs_event_id,e.magnitude,p.place_name,a.status
FROM alert a JOIN seismic_event e ON e.event_id=a.event_id
JOIN monitored_place p ON p.place_id=a.nearest_place_id
WHERE e.magnitude >= (SELECT AVG(magnitude) FROM seismic_event)
ORDER BY e.magnitude DESC FETCH FIRST 20 ROWS ONLY;
