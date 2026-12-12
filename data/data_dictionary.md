<!-- Name: CYUBAHIRO Israel | Student ID: 20251IMA127 | Group: <your group> | Project: SeismoWatch Kivu -->
# Data dictionary (logical, no Oracle types yet)

Required = NOT NULL. Unique = UNIQUE. Oracle types and sizes are added in Phase IV.

## ZONE
Purpose: named area (country) an event or place falls in.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| zone_id | surrogate key | yes | PK |
| zone_name | name of the area | yes | yes |
| country_code | 2-letter country code | yes | no |
| min_lat, max_lat, min_lon, max_lon | bounding box used to place an event in a zone | yes | no |

## SEISMIC_EVENT
Purpose: one validated earthquake.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| event_id | surrogate key | yes | PK |
| usgs_event_id | USGS id, stops duplicates | yes | UK |
| zone_id | zone the event is in | yes | FK to ZONE |
| event_time | UTC time of the event | yes | no |
| latitude, longitude | epicentre | yes | no |
| depth_km | depth in km | yes | no |
| magnitude | magnitude value | yes | no |
| mag_type | magnitude scale (mb, mww, ...) | yes | no |
| place_text | USGS description of the place | no | no |

## EVENT_STAGING
Purpose: raw rows as loaded; all values later cleaned. No foreign keys.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| staging_id | surrogate key | yes | PK |
| usgs_event_id, event_time, latitude, longitude, depth_km, magnitude, mag_type, place_text | raw copy of the CSV values | no | no |
| load_status | WAITING, LOADED or REJECTED | yes | no |
| loaded_at | when the row was loaded | yes | no |

## MONITORED_PLACE
Purpose: town or site to protect.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| place_id | surrogate key | yes | PK |
| zone_id | zone of the place | yes | FK to ZONE |
| place_name | name | yes | yes (with zone) |
| latitude, longitude | location | yes | no |

## ALERT_LEVEL
| Column | Meaning | Required | Unique |
|---|---|---|---|
| level_id | surrogate key | yes | PK |
| level_name | Green, Yellow, Orange, Red | yes | yes |
| severity_rank | order of severity | yes | yes |

## ALERT_RULE
Purpose: thresholds that decide the level (data, not code).
| Column | Meaning | Required | Unique |
|---|---|---|---|
| rule_id | surrogate key | yes | PK |
| level_id | level this rule gives | yes | FK to ALERT_LEVEL |
| min_magnitude, max_magnitude | magnitude range | yes | no |
| max_depth_km | deepest event that still triggers | yes | no |
| max_distance_km | farthest distance to a monitored place | yes | no |

## ALERT
Purpose: one alert raised for one event.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| alert_id | surrogate key | yes | PK |
| event_id | event that caused it | yes | FK to SEISMIC_EVENT |
| level_id | level assigned | yes | FK to ALERT_LEVEL |
| nearest_place_id | closest monitored place | yes | FK to MONITORED_PLACE |
| distance_km | distance to that place at alert time | yes | no |
| status | OPEN, ACKNOWLEDGED, IN_PROGRESS, CLOSED | yes | no |
| created_at | when raised | yes | no |
| closed_at | when closed; empty until CLOSED | no | no |

## RESPONDER
| Column | Meaning | Required | Unique |
|---|---|---|---|
| responder_id | surrogate key | yes | PK |
| responder_name | person or unit | yes | no |
| organization | employer | no | no |
| role_title | role | no | no |

## RESPONSE_ACTION
Purpose: junction ALERT to RESPONDER; one row per action taken.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| action_id | surrogate key | yes | PK |
| alert_id | alert acted on | yes | FK to ALERT |
| responder_id | who acted | yes | FK to RESPONDER |
| action_type | kind of action | yes | no |
| action_time | when | yes | no |
| notes | free text | no | no |

## AUDIT_LOG
Purpose: history of data changes; no foreign keys so entries survive deletes.
| Column | Meaning | Required | Unique |
|---|---|---|---|
| audit_id | surrogate key | yes | PK |
| table_name, record_id | what changed | yes | no |
| action | INSERT, UPDATE or DELETE | yes | no |
| old_value, new_value | before and after | no | no |
| changed_by, changed_at | who and when | yes | no |

## Relationships (cardinality and optionality)
| Parent | Child | Cardinality | Child side |
|---|---|---|---|
| ZONE | SEISMIC_EVENT | 1 to many | mandatory |
| ZONE | MONITORED_PLACE | 1 to many | mandatory |
| SEISMIC_EVENT | ALERT | 1 to many | optional (not every event raises an alert) |
| ALERT_LEVEL | ALERT | 1 to many | mandatory |
| ALERT_LEVEL | ALERT_RULE | 1 to many | mandatory |
| MONITORED_PLACE | ALERT | 1 to many | mandatory |
| ALERT | RESPONSE_ACTION | 1 to many | optional |
| RESPONDER | RESPONSE_ACTION | 1 to many | optional |
