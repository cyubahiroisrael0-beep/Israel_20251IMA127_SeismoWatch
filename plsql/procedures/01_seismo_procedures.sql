CREATE OR REPLACE PROCEDURE register_event(
  p_staging_id IN NUMBER,
  p_event_id OUT NUMBER
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.register_event(p_staging_id, p_event_id);
END register_event;
/

CREATE OR REPLACE PROCEDURE process_pending_events(
  p_processed OUT NUMBER,
  p_alerts_created OUT NUMBER,
  p_rejected OUT NUMBER
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.process_pending_events(p_processed, p_alerts_created, p_rejected);
END process_pending_events;
/

CREATE OR REPLACE PROCEDURE simulate_event(
  p_usgs_event_id IN VARCHAR2,
  p_staging_id OUT NUMBER
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.simulate_event(p_usgs_event_id, p_staging_id);
END simulate_event;
/

CREATE OR REPLACE PROCEDURE close_alert(
  p_alert_id IN NUMBER,
  p_closed_at IN OUT TIMESTAMP
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.close_alert(p_alert_id, p_closed_at);
END close_alert;
/

CREATE OR REPLACE PROCEDURE escalate_old_alerts(
  p_min_hours IN NUMBER,
  p_updated OUT NUMBER
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.escalate_old_alerts(p_min_hours, p_updated);
END escalate_old_alerts;
/

CREATE OR REPLACE PROCEDURE record_response(
  p_alert_id IN NUMBER,
  p_responder_id IN NUMBER,
  p_action_type IN VARCHAR2,
  p_notes IN VARCHAR2 DEFAULT NULL
)
AUTHID CURRENT_USER
IS
BEGIN
  seismo_pkg.record_response(p_alert_id, p_responder_id, p_action_type, p_notes);
END record_response;
/
