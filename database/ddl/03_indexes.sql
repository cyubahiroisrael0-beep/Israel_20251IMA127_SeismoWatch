-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu (INSY 8311 capstone, Phase IV)
-- Script     : 03_indexes.sql
-- Run as     : israel_admin, connected to your PDB
-- PRIMARY KEY and UNIQUE indexes were already placed in seismo_idx by script 01/02.
-- ============================================================

-- Foreign-key indexes (Oracle does not create these automatically)
CREATE INDEX idx_seismic_event_zone_id ON seismic_event (zone_id) TABLESPACE seismo_idx; -- FK to ZONE: joins by zone and delete checks on ZONE
CREATE INDEX idx_monitored_place_zone_id ON monitored_place (zone_id) TABLESPACE seismo_idx; -- FK to ZONE
CREATE INDEX idx_alert_rule_level_id ON alert_rule (level_id) TABLESPACE seismo_idx; -- FK to ALERT_LEVEL
CREATE INDEX idx_alert_event_id ON alert (event_id) TABLESPACE seismo_idx; -- FK to SEISMIC_EVENT (also leading column of uq_alert_event_level, kept explicit for clarity)
CREATE INDEX idx_alert_level_id ON alert (level_id) TABLESPACE seismo_idx; -- FK to ALERT_LEVEL: reports grouped by level
CREATE INDEX idx_alert_nearest_place_id ON alert (nearest_place_id) TABLESPACE seismo_idx; -- FK to MONITORED_PLACE: needed by ON DELETE SET NULL
CREATE INDEX idx_response_action_alert_id ON response_action (alert_id) TABLESPACE seismo_idx; -- FK to ALERT: needed by ON DELETE CASCADE
CREATE INDEX idx_response_action_responder_id ON response_action (responder_id) TABLESPACE seismo_idx; -- FK to RESPONDER

-- Composite index: events are searched by time range and magnitude together
CREATE INDEX idx_seismic_event_time_mag ON seismic_event (event_time, magnitude) TABLESPACE seismo_idx;
-- Function-based index: yearly reports use EXTRACT(YEAR FROM event_time)
CREATE INDEX idx_seismic_event_year ON seismic_event (EXTRACT(YEAR FROM event_time)) TABLESPACE seismo_idx;
-- Alert queue: the daily escalation job looks for open alerts by age
CREATE INDEX idx_alert_status_created ON alert (status, created_at) TABLESPACE seismo_idx;

-- Show where the indexes live (screenshot)
SELECT index_name, table_name, uniqueness, tablespace_name FROM user_indexes ORDER BY table_name, index_name;

-- ===== Execution plan before and after (run the data load first) =====
-- BEFORE: drop the composite index, take the plan, create it again, take the plan.
-- DROP INDEX idx_seismic_event_time_mag;
EXPLAIN PLAN FOR
  SELECT event_id, event_time, magnitude FROM seismic_event
  WHERE  event_time >= TIMESTAMP '2008-01-01 00:00:00' AND event_time < TIMESTAMP '2009-01-01 00:00:00'
  AND    magnitude >= 5;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
-- CREATE INDEX idx_seismic_event_time_mag ON seismic_event (event_time, magnitude) TABLESPACE seismo_idx;
-- EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'SEISMIC_EVENT');
-- Run the EXPLAIN PLAN again and compare. With 835 rows Oracle may still choose a
-- full table scan; if so, say so in your report (small tables are cheap to scan) and
-- also show the plan for a join such as the alert report on indexed foreign keys.
