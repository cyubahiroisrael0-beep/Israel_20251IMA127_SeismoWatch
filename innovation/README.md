# SeismoWatch Kivu Innovation

## Type
Smart automation and monitoring dashboard using Streamlit, Python (`oracledb`),
and Oracle `DBMS_SCHEDULER`.

## What it does
The loader reads `data/raw/query.csv` and inserts missing event IDs into
`EVENT_STAGING`. Oracle Scheduler runs the hourly staging processor and daily
24-hour escalation. The Streamlit dashboard reads `VW_ALERT_REPORT`, event
counts, and staging counts from Oracle. It displays alert levels, monthly
trends, zones, KPIs, and a filterable alert table. The dashboard is read-only;
business rules remain in PL/SQL.

Install the jobs after the schema, `SEISMO_PKG`, and Phase VI trigger script
are ready. Run `database/ddl/05_phase7_staging_migration.sql`, recompile
`plsql/packages/01_seismo_pkg.sql`, then run
`plsql/automation/01_phase7_automation.sql`. Use
`plsql/automation/02_verify_phase7.sql` for Scheduler run history and staging
outcomes. `plsql/automation/03_phase7_demo.sql` replays a registered event
through the same processor as the hourly job. Full Phase VII notes are in
[`../docs/phase7_report.md`](../docs/phase7_report.md).

## Run the dashboard

From the repository root, install the innovation dependencies:

```powershell
python -m pip install -r innovation/requirements.txt
```

Set the Oracle connection environment variables in the same terminal:

```powershell
$env:ORACLE_DSN = "localhost:1521/b_20251ima127_israel_seismo_db"
$env:ORACLE_USER = "israel_admin"
$env:ORACLE_PASSWORD = "<your database password>"
$env:ORACLE_CLIENT_LIB_DIR = "C:\OracleOne\WINDOWS.X64_193000_db_home\bin"
```

`ORACLE_CLIENT_LIB_DIR` is optional when using python-oracledb thin mode. Then
start the app:

```powershell
python -m streamlit run innovation/app.py
```

Streamlit prints a local URL (normally `http://localhost:8501`) to open in a
browser. The dashboard requires the `VW_ALERT_REPORT` view created by
`database/ddl/04_views.sql`. Its data cache refreshes every 30 seconds.
It displays the Oracle service/PDB name and the timestamp of the data snapshot
so exported evidence can be tied to the database state it shows.

## Run the loader

With the same Oracle environment variables configured, run:

```powershell
python innovation/loader.py
```

The loader is safe to rerun: existing USGS event IDs already in `EVENT_STAGING`
are skipped, so previously cleaned staging rows and their load statuses remain
unchanged.

No password is stored in source control. Use a read-only database account for
dashboard deployments rather than the project DBA account.

## Security
- Oracle bind variables are used by all parameterized statements.
- The account should be granted only the privileges needed to stage and read the package outputs. The Scheduler owner needs the additional job privileges used during installation.
- The Phase VI compound and simple triggers remain active and deny weekday/holiday writes.
