# SeismoWatch Kivu

**Earthquake Register, Alert Classification and Response Tracker for the Great Lakes Region**

| | |
|---|---|
| **Student** | CYUBAHIRO Israel |
| **Student ID** | 20251IMA127 |
| **Course** | INSY 8311, Database Development with PL/SQL |
| **Instructor** | Eric Maniraguha |
| **GitHub** | https://github.com/cyubahiroisrael0-beep/Israel_20251IMA127_SeismoWatch |

## Problem statement

The Kivu rift, in the western branch of the East African Rift, is one of the most seismically active parts of the rift system. On 3 February 2008 an Mw 5.9 earthquake near Bukavu and Cyangugu caused widespread damage in DR Congo and Rwanda, with 1,090 injured and nearly 5,000 buildings damaged according to OCHA figures reported by d'Oreye et al. (2011).

Earthquake information for the region reaches the public mainly through global catalogues such as the USGS. These catalogues describe events, but they are designed to inform rather than to record local case handling: which alert level an event received, who was assigned to respond, and when the case was closed. Without such a record, late or unanswered alerts are hard to see.

## Objectives

**Main objective:** build an Oracle PL/SQL database that registers earthquake events for the Kivu region, classifies eligible events into alert levels using rules stored in the database, and tracks response from open to closed.

**Specific objectives:**
1. Design a normalized (3NF) schema for events, zones, alert rules, alerts, responders, response actions and audit records.
2. Load real earthquake records from the USGS catalogue; the current dataset query is an 800 km-radius regional sample, not a strict 300 km Lake Kivu subset.
3. Classify each event automatically with a PL/SQL function and reject impossible readings with triggers.
4. Track every alert through OPEN, ACKNOWLEDGED, IN_PROGRESS and CLOSED, and provide a routine to escalate alerts that wait too long.
5. Provide an auditable response workflow, hourly ingestion processing, and daily escalation of unanswered alerts.

## Data source

USGS Earthquake Catalog (ComCat), accessed through the FDSN Event Web Service in CSV format: https://earthquake.usgs.gov/fdsnws/event/1/

The query and download notes are in [`data/README.md`](data/README.md). USGS-authored data are in the U.S. public domain, and the catalogue holds no personal information.

## Innovation

**Option:** Smart automation.
**Tools:** Oracle `DBMS_SCHEDULER`, a PL/SQL processing package, an on-demand Python `oracledb` loader, and a read-only Streamlit monitoring dashboard.

- The Python loader stages records on demand; an hourly Oracle job validates and registers waiting events and raises alerts based on stored rules.
- A daily Oracle job escalates unanswered active alerts older than 24 hours. Historical events can be replayed into staging for a live demonstration.
- See the [Phase VII report](docs/phase7_report.md) and [business process](docs/business_process/business_process.md) for implementation details, execution steps, and verification results.

All business rules stay in PL/SQL. The loader only moves data into the staging table. The dashboard is read-only and shows event/alert KPIs, monthly trends, alert levels, zones, and filterable alert records. See [`innovation/README.md`](innovation/README.md) to start it.

## Tables

`SEISMIC_EVENT`, `EVENT_STAGING`, `ZONE`, `MONITORED_PLACE`, `ALERT_LEVEL`, `ALERT_RULE`, `ALERT`, `RESPONDER`, `RESPONSE_ACTION`, `AUDIT_LOG`

## Implemented PL/SQL features

| Feature | Where it is used |
|---|---|
| Procedure `register_event` | Validates a staged event and inserts it, rejecting duplicates |
| Function `classify_alert` | Returns Green, Yellow, Orange or Red from magnitude, depth and distance to a monitored place |
| Procedures `record_response`, `close_alert` | Record responder action; closure requires a response action |
| Procedure `simulate_event` | Copies a historical event into staging under a synthetic replay ID for demonstration |
| Cursor | Processes staged rows with row-level rejection; escalation selects unanswered alerts older than the supplied threshold |
| Constraints | Reject invalid magnitude, depth, latitude and longitude values |
| Security triggers | Restrict manual event, alert and response-action writes to weekends; record allowed/denied attempts in `SECURITY_ACTION_LOG` |
| Restriction exception | Trusted Scheduler package can process jobs on weekdays; its writes remain logged |
| Scheduler jobs | Hourly waiting-row ingestion and daily 24-hour escalation |
| Package `seismo_pkg` | Groups registration, processing, replay, response routines, functions and exceptions |
| Exceptions | Custom errors for invalid magnitude, duplicate event and invalid status change |

The alert levels are project rules used to demonstrate database logic. They are not an official earthquake warning service.

## PDB and identity

- PDB: `b_20251ima127_israel_seismo_db`
- Admin: `israel_admin`
- Group: B

## How to run

1. Run `database/setup/01_create_pdb.sql` as SYSDBA in `CDB$ROOT`.
2. Run `database/setup/02_create_user.sql` as SYSDBA.
3. Run `database/setup/03_tablespaces.sql` inside the PDB.
4. Run `database/setup/04_archive_log.sql` in `CDB$ROOT` only on a local Oracle installation.
5. Run `database/setup/05_verify.sql` as the PDB admin and capture the output.
6. Run `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, and `04_views.sql`.
7. Run `database/ddl/05_phase7_staging_migration.sql` (safe for new or existing schemas).
8. For the SQL*Plus load used in the verified run, execute `database/dml/05_staging_insert.sql`; then run `database/dml/06_clean.sql` and `database/dml/07_load_tables.sql`. `database/dml/05_staging_load.sql` is the alternative Oracle external-table route and requires copying the CSV to the database server and setting the directory path for that OS.
9. Run `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, and `10_validation.sql`.
10. Run `plsql/packages/01_seismo_pkg.sql`.
11. Run `plsql/functions/01_classify_alert.sql` and `plsql/procedures/01_seismo_procedures.sql` to install standalone phase entry points. They delegate to `SEISMO_PKG`; the package remains the source of business logic.
12. Run `plsql/triggers/01_security_rule.sql` and `plsql/analytics/01_window_analyses.sql`, then `queries/audit_security_queries.sql`.
13. Run `plsql/automation/01_phase7_automation.sql` to enable the hourly and daily jobs. Check them with `02_verify_phase7.sql`; run `03_phase7_demo.sql` for a historical replay.

## Submission and presentation

- [Final presentation (PowerPoint)](docs/presentation/b_20251IMA127_Israel_SeismoWatch_presentation.pptx)
- [Final presentation (PDF)](docs/presentation/b_20251IMA127_Israel_SeismoWatch_presentation.pdf)
- [Presentation generator](create_presentation.ps1)
- [Business process and implementation status](docs/business_process/business_process.md)
- [Business process diagram](docs/business_process/business_process.png)
- [ERD with relationship arrows](docs/design/erd.png)
- [Data dictionary and FK optionality](docs/design/data_dictionary.md)
- [Phase VII smart automation report](docs/phase7_report.md)
- [Phase VII Scheduler installation](plsql/automation/01_phase7_automation.sql)
- [Live innovation dashboard evidence](screenshots/innovation_dashboard.png)

The 14-slide deck summarizes the implemented database and dashboard, Phase VII
automation, live replay and escalation results, trace evidence, and known
limitations. Use the PDF for upload and the PowerPoint for the oral presentation.

## Repository structure

```
b_20251ima127_israel_seismo_watch/
├── README.md
├── data/raw/query.csv, data/dataset_card.md
├── docs/research, docs/proposal, docs/design, docs/business_process, docs/pipeline, docs/presentation
├── database/setup, database/ddl, database/dml, database/tests
├── plsql/functions, plsql/procedures, plsql/packages, plsql/analytics, plsql/triggers
├── innovation/app.py, innovation/loader.py, innovation/README.md
├── queries/ and tests/
└── trace/ and screenshots/
```

`database/ddl` and `database/dml` are the canonical SQL folders. Do not use
separate root-level `DDL` or `DML` copies.

## Data pipeline and challenges

USGS CSV -> on-demand Python staging loader -> hourly Scheduler validation and registration -> nearest-place/rule matching -> alerts -> daily unanswered-alert escalation -> read-only Streamlit dashboard. Security attempt triggers retain their own records in `SECURITY_ACTION_LOG`; the separate `AUDIT_LOG` table is not populated by submitted code. Diagram: [docs/business_process/business_process.png](docs/business_process/business_process.png).

**Challenges:** missing USGS measurement fields, text-to-number/date conversion, duplicate prevention, multi-table referential loads, autonomous trigger auditing and keeping final scripts runnable in Oracle. **Solutions:** count and document quality, validate staging conversions, load parent tables first, use autonomous audit transactions and bind variables, and place transaction control outside subprograms.

**Future work:** role-based responder accounts, public incident map, push alerts, confidence intervals and forecasting, production credential management, and monitoring of the next daily recurrence.

## References

Delvaux, D., Mulumba, J.-L., Sebagenzi, M. N. S., Fiama Bondo, S., Kervyn, F., & Havenith, H.-B. (2017). Seismic hazard assessment of the Kivu rift segment based on a new seismotectonic zonation model (western branch, East African Rift system). *Journal of African Earth Sciences, 134*, 831–855. https://doi.org/10.1016/j.jafrearsci.2016.10.004

d'Oreye, N., González, P. J., Shuler, A., Oth, A., et al. (2011). Source parameters of the 2008 Bukavu-Cyangugu earthquake estimated from InSAR and teleseismic data. *Geophysical Journal International, 184*(2), 934–948. https://doi.org/10.1111/j.1365-246X.2010.04899.x

Oracle. (n.d.). *Using jobs* [Oracle Database Administrator's Guide, 11g Release 1]. https://docs.oracle.com/cd/B28359_01/server.111/b28310/scheduse002.htm

U.S. Geological Survey. (n.d.-a). *FDSN event web service documentation*. https://earthquake.usgs.gov/fdsnws/event/1/

U.S. Geological Survey. (n.d.-b). *M 5.9 - 20 km N of Cyangugu, Rwanda* [Event page]. https://earthquake.usgs.gov/earthquakes/eventpage/iscgem13213409

U.S. Geological Survey. (n.d.-c). *How should I cite a USGS website or publication?* https://www.usgs.gov/faqs/how-should-i-cite-a-usgs-website-or-publication

U.S. Geological Survey. (2008). *Magnitude 5.9 - Lac Kivu region, Dem. Rep. of the Congo* [Archived earthquake summary]. https://webarchive.library.unt.edu/eot2008/20090508025943/http://earthquake.usgs.gov/eqcenter/eqinthenews/2008/us2008mzam
