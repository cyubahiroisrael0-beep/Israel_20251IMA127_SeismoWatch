<!-- Name: CYUBAHIRO Israel | Student ID: 20251IMA127 | Group: <your group> | Project: SeismoWatch Kivu -->
# Normalization: from the USGS CSV to 3NF

Raw file: data/raw/query.csv (835 rows). One row = one earthquake event.

## UNF: the raw rows

| id | time | latitude | longitude | depth | mag | magType | place |
|---|---|---|---|---|---|---|---|
| usp0004e9r | 1990-09-04T01:48:00.760Z | -0.479 | 29.085 | 10 | 5.4 | mw | 72 km SSW of Butembo, Democratic Republic of the Congo |
| usp0004eus | 1990-09-18T04:55:42.030Z | -4.061 | 29.483 | 10 | 5.0 | mb | 10 km SSE of Rumonge, Burundi |
| usp0004j6j | 1990-12-15T20:56:51.300Z | 0.18 | 29.529 | 18.2 | 4.7 | mb | 26 km E of Butembo, Democratic Republic of the Congo |
| usp0004jda | 1990-12-20T18:37:44.190Z | -0.318 | 29.46 | 33 | 4.5 | mb | 54 km SSE of Butembo, Democratic Republic of the Congo |

The file has 22 columns. The place column packs distance, direction, town and country into one text value, and 8 error and station-count columns are often empty.

## 1NF

Every column holds one value and the key is the USGS id.

| usgs_event_id | event_time | latitude | longitude | depth_km | magnitude | mag_type | place_text |
|---|---|---|---|---|---|---|---|
| usp0004e9r | 1990-09-04 01:48:00 | -0.479 | 29.085 | 10 | 5.4 | mw | 72 km SSW of Butembo, Democratic Republic of the Congo |
| usp0004eus | 1990-09-18 04:55:42 | -4.061 | 29.483 | 10 | 5.0 | mb | 10 km SSE of Rumonge, Burundi |
| usp0004j6j | 1990-12-15 20:56:51 | 0.18 | 29.529 | 18.2 | 4.7 | mb | 26 km E of Butembo, Democratic Republic of the Congo |

Dependency removed: non-atomic value and unused columns. The time text is converted to one timestamp value, and nst, gap, dmin, rms and the four error columns are dropped because many are empty (for example dmin 54%, magError 55%) and no project rule uses them. updated, net, type, status, locationSource and magSource are dropped because they hold one constant value in all 835 rows (net = us, type = earthquake, status = reviewed).

## 2NF

The key is a single column (usgs_event_id), so no partial dependency can exist. A surrogate key event_id is added and usgs_event_id becomes a unique column (UK), so the same USGS event cannot be stored twice.

| event_id | usgs_event_id (UK) | event_time | latitude | longitude | depth_km | magnitude | mag_type | place_text |
|---|---|---|---|---|---|---|---|---|
| 1 | usp0004e9r | 1990-09-04 01:48:00 | -0.479 | 29.085 | 10 | 5.4 | mw | 72 km SSW of Butembo, DR Congo |
| 2 | usp0004eus | 1990-09-18 04:55:42 | -4.061 | 29.483 | 10 | 5.0 | mb | 10 km SSE of Rumonge, Burundi |
| 3 | usp0004j6j | 1990-12-15 20:56:51 | 0.18 | 29.529 | 18.2 | 4.7 | mb | 26 km E of Butembo, DR Congo |

## 3NF

Transitive dependency removed: country (and the geographic area) depends on the zone the event falls in, not on the event itself (event_id -> zone_id -> zone_name, country_code, bounding box). Zone data moves to ZONE and SEISMIC_EVENT keeps only zone_id.

| zone_id | zone_name | country_code |
|---|---|---|
| 1 | Eastern DR Congo (Kivu) | CD |
| 2 | Rwanda | RW |
| 3 | Burundi | BI |
| 4 | Uganda | UG |
| 5 | Tanzania | TZ |

| event_id | usgs_event_id | zone_id | event_time | magnitude |
|---|---|---|---|---|
| 1 | usp0004e9r | 1 | 1990-09-04 01:48:00 | 5.4 |
| 2 | usp0004eus | 3 | 1990-09-18 04:55:42 | 5.0 |
| 3 | usp0004j6j | 1 | 1990-12-15 20:56:51 | 4.7 |

(Zone assignment of the 2 rows without a "town, country" ending, usp000bt35 and us6000k03l, is decided from their coordinates against the zone bounding boxes.)

Further tables created to remove other transitive dependencies or repeating groups:

| Table | Why it exists | Dependency removed |
|---|---|---|
| ALERT_LEVEL | level name depends on the level, not on the alert | transitive (alert -> level_id -> level_name, severity_rank) |
| ALERT_RULE | thresholds belong to a level and can have several rules per level | repeating group of thresholds per level |
| MONITORED_PLACE | a town or site to protect has its own coordinates and zone | transitive (place -> zone) |
| ALERT | one alert per event and level, with the nearest place | an event can have several alerts over time |
| RESPONDER | a person is stored once, not repeated in every action | transitive (action -> responder -> name, organization, role) |
| RESPONSE_ACTION | junction between ALERT and RESPONDER (many-to-many) | many-to-many resolved |
| EVENT_STAGING | raw landing table, no keys to other tables by design | not a normalised entity |
| AUDIT_LOG | history of changes, no foreign keys by design so entries survive | not a normalised entity |

Two honest notes: ALERT.distance_km can be recalculated from the event and the nearest place, so storing it is a deliberate snapshot of the value at the time of the alert. The nearest town in place_text (for example Butembo) is kept as descriptive text, not as a foreign key, because it comes from USGS and is not a monitored place.

## Raw field mapping (Phase IV cleaning checklist)

| Raw field | Target | Conversion |
|---|---|---|
| id | SEISMIC_EVENT.usgs_event_id | trim |
| time | SEISMIC_EVENT.event_time | text to TIMESTAMP (remove T and Z) |
| latitude, longitude | SEISMIC_EVENT.latitude, longitude | text to NUMBER |
| depth | SEISMIC_EVENT.depth_km | text to NUMBER |
| mag | SEISMIC_EVENT.magnitude | text to NUMBER |
| magType | SEISMIC_EVENT.mag_type | trim, lower-case (7 variants) |
| place | SEISMIC_EVENT.place_text; country decides ZONE | trim; extract text after the last comma |
| nst, gap, dmin, rms, horizontalError, depthError, magError, magNst | dropped | often empty, no rule uses them |
| updated, net, type, status, locationSource, magSource | dropped | constant or only about the USGS record |
| (loader) | EVENT_STAGING.load_status, loaded_at | added by the loader |
