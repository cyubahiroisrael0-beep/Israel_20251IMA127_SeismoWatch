-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
-- Run each rejected statement separately and record the ORA error.
-- NOT NULL
INSERT INTO zone(zone_name,country_code,min_lat,max_lat,min_lon,max_lon) VALUES(NULL,'XX',-1,1,20,31);

-- UNIQUE
INSERT INTO zone(zone_name,country_code,min_lat,max_lat,min_lon,max_lon) VALUES('Eastern DR Congo','XX',-5,1,20,31);

-- CHECK
INSERT INTO seismic_event(usgs_event_id,zone_id,event_time,latitude,longitude,depth_km,magnitude,mag_type)
VALUES('TEST-LAT',1,SYSTIMESTAMP,91,29,10,5,'mb');

-- FOREIGN KEY
INSERT INTO seismic_event(usgs_event_id,zone_id,event_time,latitude,longitude,depth_km,magnitude,mag_type)
VALUES('TEST-FK',-999,SYSTIMESTAMP,-2,29,10,5,'mb');

-- PRIMARY KEY
INSERT INTO alert_level(level_id,level_name,severity_rank) VALUES(1,'Test',99);
