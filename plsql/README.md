# Phase V — PL/SQL Design Answers

## Standalone phase entry points

`functions/01_classify_alert.sql` installs a SQL-callable `CLASSIFY_ALERT` function. `procedures/01_seismo_procedures.sql` installs standalone entry points for registration, staged processing, replay, response, closure, and escalation. These thin entry points delegate to `SEISMO_PKG` so validation and business rules remain centralized. Run `packages/01_seismo_pkg.sql` first, then the function and procedure scripts.

## 1. Business problems and database location
`SEISMO_PKG.REGISTER_EVENT` validates a staged USGS row, prevents duplicates and creates a seismic event. `CLOSE_ALERT` requires evidence of a response before closure. `ESCALATE_OLD_ALERTS` updates old open cases in bulk. `RECORD_RESPONSE` stores a responder action. These belong in the database because all clients must receive the same validation and status rules, including the Python innovation and SQL users.

## 2. Column changes
Subprogram parameters use `%TYPE` and cursors use table row types where possible. The package spec fixes public parameter names but not storage widths; it reads `event_staging%ROWTYPE` and `alert.alert_id%TYPE`. Future sizes can therefore change without recompiling parameter width assumptions.

## 3. Values that change
Magnitude bands, depth limits and distance limits are stored in `ALERT_RULE`, not hard-coded. Escalation hours are passed as an IN parameter. Future holiday dates are stored in `HOLIDAYS`.

## 4. Exceptions
The package converts no-staging-row/no-zone, duplicate event, invalid magnitude and missing alert to clear application messages (`ORA-20003` to `ORA-20006`). The report, application or caller can display the text returned by `SQLERRM`.

## 5. Commit ownership
Data-changing procedures do not commit. The calling program owns the transaction so it can add several operations, call `SAVEPOINT`, and roll back an incomplete workflow. The staging loader commits once after a complete batch.

## 6. Window functions
Ranking identifies the strongest event per year. `LAG`/`LEAD` show event frequency changes. Running totals show whether seismic activity is accumulating. The average-distance window shows how close recent alerts are to protected places, supporting station placement and response planning.

## 7. Compilation proof
Run `SELECT object_name,status FROM user_objects WHERE object_type IN ('PACKAGE','PACKAGE BODY','TRIGGER','FUNCTION','PROCEDURE') ORDER BY object_name`. Zero `INVALID` rows proves successful compilation.

## 8. Naming convention
Names use prefixes `p_`/`v_` for parameters and variables, `c_` for cursors, `seismo_pkg` for the package, `e_` for exceptions and `trg_` for triggers. Consistent names make ownership and purpose visible during defence and future maintenance.

## Phase VII automation
See [`automation/01_phase7_automation.sql`](automation/01_phase7_automation.sql) for the enabled hourly ingestion and daily escalation jobs, [`automation/03_phase7_demo.sql`](automation/03_phase7_demo.sql) for historical-event replay, and [`../docs/phase7_report.md`](../docs/phase7_report.md) for requirements, installation order, and verification.
