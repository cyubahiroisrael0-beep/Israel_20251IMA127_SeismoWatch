-- ============================================================
-- Name       : CYUBAHIRO Israel
-- Student ID : 20251IMA127
-- Group      : B
-- Project    : SeismoWatch Kivu
-- ============================================================
-- 1. Rank each event within its year by magnitude.
SELECT EXTRACT(YEAR FROM event_time) event_year, usgs_event_id, magnitude,
       RANK() OVER (PARTITION BY EXTRACT(YEAR FROM event_time) ORDER BY magnitude DESC) magnitude_rank
FROM seismic_event ORDER BY event_year, magnitude_rank;

-- 2. Compare each event with the previous event in chronological order.
SELECT event_time, magnitude,
       LAG(magnitude) OVER (ORDER BY event_time) previous_magnitude,
       magnitude-LAG(magnitude) OVER (ORDER BY event_time) magnitude_change
FROM seismic_event;

-- 3. Show the next event for the response queue.
SELECT event_time, magnitude,
       LEAD(event_time) OVER (ORDER BY event_time) next_event_time
FROM seismic_event;

-- 4. Running total of the most recent 365-day count using an aggregate window.
SELECT EXTRACT(YEAR FROM event_time) event_year,
       COUNT(*) alerts_this_year,
       SUM(COUNT(*)) OVER (ORDER BY EXTRACT(YEAR FROM event_time)) running_event_count
FROM seismic_event GROUP BY EXTRACT(YEAR FROM event_time);

-- 5. Rank alert levels and show running average distance.
SELECT l.level_name, a.distance_km,
       AVG(a.distance_km) OVER (PARTITION BY l.level_id ORDER BY a.created_at ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) running_avg_km,
       ROW_NUMBER() OVER (PARTITION BY l.level_id ORDER BY a.created_at) alert_sequence
FROM alert a JOIN alert_level l ON l.level_id=a.level_id;
