# SeismoWatch Kivu business process

**CYUBAHIRO Israel | Student ID 20251IMA127 | Group B**

![SeismoWatch business process](business_process.png)

## Process overview

1. **Acquire source data.** USGS ComCat event rows are collected as a CSV snapshot of 835 source records. One synthetic replay is in the current PDB; the dataset card and README document the source query radius.
2. **Load to staging.** The SQL*Plus insert script or the Python loader writes raw text values to `EVENT_STAGING`. The loader is an ingestion utility, not a scheduler.
3. **Clean and validate.** `database/dml/06_clean.sql` trims text, lower-cases magnitude types, normalizes timestamps, rejects rows with non-convertible numeric/date fields, and removes duplicate source IDs from staging.
4. **Register events.** `database/dml/07_load_tables.sql` maps the source country to a `ZONE`, converts values to Oracle types, and inserts eligible rows into `SEISMIC_EVENT`. `seismo_pkg.register_event` is also available for row-at-a-time registration. The verified bulk load registered 835 events.
5. **Find the nearest monitored place and classify.** The bulk load computes great-circle distance to monitored places, then matches magnitude, depth, and distance against `ALERT_RULE`. `seismo_pkg.classify_alert` provides the equivalent package-level rule lookup. These thresholds are academic project rules, not an official warning scale.
6. **Create alerts.** Matching events receive an `ALERT` with its level, nearest place, distance snapshot, creation time, and `OPEN` status. The verified database contained 344 alerts.
7. **Record and manage response.** `seismo_pkg.record_response` records a responder action. `close_alert` requires at least one action before closure; the daily job moves unanswered alerts older than 24 hours to `IN_PROGRESS`. Triggers restrict manual writes to weekends and deny them on weekdays and public holidays; trusted Scheduler execution is separately audited.
8. **Monitor read-only.** The Streamlit dashboard reads the reporting view and presents event/alert totals, level and time summaries, filters, and alert rows. It does not write or dispatch alerts.

## Implemented versus planned

| Capability | Status in this submission |
|---|---|
| CSV staging, cleaning, bulk event/alert load | Implemented and run; the source load registered 835 events and created 344 alerts. |
| PL/SQL registration, classification, response, close, and escalation routines | Implemented and compiled. The normal bulk load uses `07_load_tables.sql`; the package routines process waiting rows and manage individual workflow operations. |
| Streamlit monitoring dashboard | Implemented and verified as read-only against Oracle. |
| Security attempt logging | Implemented for guarded `SEISMIC_EVENT`, `ALERT`, and `RESPONSE_ACTION` writes in `SECURITY_ACTION_LOG`. |
| `AUDIT_LOG` change history | Table and constraints exist; no trigger or package that populates it was found in the submitted implementation. |
| Hourly ingestion and daily escalation jobs | Installed and enabled by `plsql/automation/01_phase7_automation.sql`. A timed hourly ingestion run and one scheduler-invoked daily escalation run both succeeded; the next scheduled daily occurrence remains pending. |
| Historical replay | Implemented and run through `seismo_pkg.simulate_event` and `plsql/automation/03_phase7_demo.sql`; one synthetic event and one Red alert were created. |
| Successful human response/closure demonstration | Not verified. There are no response actions; the recorded manual weekday write attempt was denied by the security trigger. |

## Current PDB after Phase VII verification

The original source load remains 835 USGS events and 344 matching alerts. The live replay added one synthetic event and one Red alert. The scheduler escalation test moved the 344 aged, unanswered source alerts to `IN_PROGRESS`; the newly created replay alert remains `OPEN`. There are currently zero response actions, so the status is automated escalation—not a completed human response.

## Run the demonstrated data flow

From the project root, connect to the PDB as `israel_admin` and run the applicable scripts in order:

1. `database/dml/05_staging_insert.sql`
2. `database/dml/06_clean.sql`
3. `database/dml/07_load_tables.sql`
4. `database/ddl/05_phase7_staging_migration.sql` (for an existing Phase VI schema).
5. `plsql/packages/01_seismo_pkg.sql` and `plsql/triggers/01_security_rule.sql`.
6. `plsql/automation/01_phase7_automation.sql` to enable the Scheduler jobs.
7. Start the dashboard using the instructions in `innovation/README.md`.

The staging insert script is the SQL*Plus route used for the verified dataset. `innovation/loader.py` is an alternative on-demand loader. Scheduler job installation and successful run history must be verified separately on the target PDB.
