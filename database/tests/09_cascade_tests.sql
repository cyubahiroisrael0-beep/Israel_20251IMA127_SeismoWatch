-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
-- CASCADE: delete a temporary alert and confirm its response actions are deleted.
INSERT INTO alert(event_id,level_id,distance_km,status)
SELECT MIN(event_id),1,1,'OPEN' FROM seismic_event;
INSERT INTO response_action(alert_id,responder_id,action_type)
SELECT alert_id,MIN(responder_id),'OTHER' FROM alert,responder
WHERE status='OPEN' AND alert_id=(SELECT MAX(alert_id) FROM alert) GROUP BY alert_id;
SELECT COUNT(*) response_before FROM response_action WHERE alert_id=(SELECT MAX(alert_id) FROM alert);
DELETE FROM alert WHERE alert_id=(SELECT MAX(alert_id) FROM alert);
SELECT COUNT(*) response_after FROM response_action WHERE alert_id=(SELECT MAX(alert_id) FROM alert);
ROLLBACK;

-- SET NULL: inspect then delete a temporary monitored place.
SELECT COUNT(*) alerts_before FROM alert WHERE nearest_place_id=(SELECT MIN(place_id) FROM monitored_place);
DELETE FROM monitored_place WHERE place_id=(SELECT MIN(place_id) FROM monitored_place);
SELECT COUNT(*) alerts_set_null FROM alert WHERE nearest_place_id IS NULL;
ROLLBACK;

-- NO ACTION: reject deletion of a zone used by events.
DELETE FROM zone WHERE zone_id=(SELECT zone_id FROM seismic_event FETCH FIRST 1 ROW ONLY);
