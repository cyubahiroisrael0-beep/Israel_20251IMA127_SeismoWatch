-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase IV)
-- Script     : 02_constraints.sql
-- Run as     : israel_admin, connected to your PDB
-- ============================================================

-- UNIQUE
ALTER TABLE zone ADD CONSTRAINT uq_zone_zone_name UNIQUE (zone_name) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT uq_seismic_event_usgs_id UNIQUE (usgs_event_id) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE alert_level ADD CONSTRAINT uq_alert_level_level_name UNIQUE (level_name) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE alert_level ADD CONSTRAINT uq_alert_level_rank UNIQUE (severity_rank) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE monitored_place ADD CONSTRAINT uq_monitored_place_name UNIQUE (place_name, zone_id) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT uq_alert_event_level UNIQUE (event_id, level_id) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;
ALTER TABLE responder ADD CONSTRAINT uq_responder_name UNIQUE (responder_name) USING INDEX TABLESPACE seismo_idx ENABLE VALIDATE;

-- CHECK
ALTER TABLE zone ADD CONSTRAINT ck_zone_country_code CHECK (LENGTH(country_code) = 2) ENABLE VALIDATE;
ALTER TABLE zone ADD CONSTRAINT ck_zone_lat_order CHECK (min_lat < max_lat) ENABLE VALIDATE;
ALTER TABLE zone ADD CONSTRAINT ck_zone_lon_order CHECK (min_lon < max_lon) ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT ck_seismic_event_latitude CHECK (latitude BETWEEN -90 AND 90) ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT ck_seismic_event_longitude CHECK (longitude BETWEEN -180 AND 180) ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT ck_seismic_event_depth CHECK (depth_km BETWEEN 0 AND 800) ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT ck_seismic_event_magnitude CHECK (magnitude BETWEEN 0 AND 10) ENABLE VALIDATE;
ALTER TABLE seismic_event ADD CONSTRAINT ck_seismic_event_mag_type CHECK (mag_type = LOWER(mag_type)) ENABLE VALIDATE;
ALTER TABLE event_staging ADD CONSTRAINT ck_event_staging_status CHECK (load_status IN ('WAITING','LOADED','REJECTED')) ENABLE VALIDATE;
ALTER TABLE monitored_place ADD CONSTRAINT ck_monitored_place_lat CHECK (latitude BETWEEN -90 AND 90) ENABLE VALIDATE;
ALTER TABLE monitored_place ADD CONSTRAINT ck_monitored_place_lon CHECK (longitude BETWEEN -180 AND 180) ENABLE VALIDATE;
ALTER TABLE alert_level ADD CONSTRAINT ck_alert_level_rank CHECK (severity_rank > 0) ENABLE VALIDATE;
ALTER TABLE alert_rule ADD CONSTRAINT ck_alert_rule_mag_range CHECK (min_magnitude <= max_magnitude) ENABLE VALIDATE;
ALTER TABLE alert_rule ADD CONSTRAINT ck_alert_rule_depth CHECK (max_depth_km > 0) ENABLE VALIDATE;
ALTER TABLE alert_rule ADD CONSTRAINT ck_alert_rule_distance CHECK (max_distance_km > 0) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT ck_alert_distance CHECK (distance_km >= 0) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT ck_alert_status CHECK (status IN ('OPEN','ACKNOWLEDGED','IN_PROGRESS','CLOSED')) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT ck_alert_closed CHECK ((status = 'CLOSED' AND closed_at IS NOT NULL) OR (status <> 'CLOSED' AND closed_at IS NULL)) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT ck_alert_close_time CHECK (closed_at IS NULL OR closed_at >= created_at) ENABLE VALIDATE;
ALTER TABLE response_action ADD CONSTRAINT ck_response_action_type CHECK (action_type IN ('ACKNOWLEDGED','FIELD_VISIT','PUBLIC_NOTICE','DAMAGE_ASSESSMENT','OTHER')) ENABLE VALIDATE;
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_action CHECK (action IN ('INSERT','UPDATE','DELETE')) ENABLE VALIDATE;

-- FOREIGN KEY (delete rule in the clause; NO ACTION is Oracle's default and writes nothing)
ALTER TABLE seismic_event ADD CONSTRAINT fk_seismic_event_zone FOREIGN KEY (zone_id) REFERENCES zone (zone_id) ENABLE VALIDATE;
ALTER TABLE monitored_place ADD CONSTRAINT fk_monitored_place_zone FOREIGN KEY (zone_id) REFERENCES zone (zone_id) ENABLE VALIDATE;
ALTER TABLE alert_rule ADD CONSTRAINT fk_alert_rule_level FOREIGN KEY (level_id) REFERENCES alert_level (level_id) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT fk_alert_event FOREIGN KEY (event_id) REFERENCES seismic_event (event_id) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT fk_alert_level FOREIGN KEY (level_id) REFERENCES alert_level (level_id) ENABLE VALIDATE;
ALTER TABLE alert ADD CONSTRAINT fk_alert_nearest_place FOREIGN KEY (nearest_place_id) REFERENCES monitored_place (place_id) ON DELETE SET NULL ENABLE VALIDATE;
ALTER TABLE response_action ADD CONSTRAINT fk_response_action_alert FOREIGN KEY (alert_id) REFERENCES alert (alert_id) ON DELETE CASCADE ENABLE VALIDATE;
ALTER TABLE response_action ADD CONSTRAINT fk_response_action_responder FOREIGN KEY (responder_id) REFERENCES responder (responder_id) ENABLE VALIDATE;

-- Status of every constraint (take a screenshot)
SET LINESIZE 200 PAGESIZE 100
COLUMN constraint_name FORMAT A32
COLUMN table_name FORMAT A18
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('ZONE','ALERT_LEVEL','RESPONDER','MONITORED_PLACE','ALERT_RULE','SEISMIC_EVENT','ALERT','RESPONSE_ACTION','EVENT_STAGING','AUDIT_LOG')
ORDER  BY table_name, constraint_type, constraint_name;
