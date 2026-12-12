SET ECHO OFF
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 200
SET SERVEROUTPUT ON

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'SEISMO_RANGE';
ALTER SESSION SET SQL_TRACE = TRUE;

SELECT a.alert_id,
       e.usgs_event_id,
       e.event_time,
       e.magnitude,
       l.level_name,
       z.zone_name,
       a.distance_km
FROM alert a
JOIN seismic_event e ON e.event_id = a.event_id
JOIN alert_level l ON l.level_id = a.level_id
JOIN zone z ON z.zone_id = e.zone_id
WHERE e.event_time >= TIMESTAMP '2008-01-01 00:00:00'
  AND e.event_time <  TIMESTAMP '2009-01-01 00:00:00'
  AND e.magnitude >= 4.0
ORDER BY e.event_time, a.alert_id;

ALTER SESSION SET SQL_TRACE = FALSE;

SELECT value AS trace_file
FROM v$diag_info
WHERE name = 'Default Trace File';
