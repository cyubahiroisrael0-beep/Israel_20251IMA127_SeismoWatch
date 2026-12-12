import os
from datetime import datetime

import oracledb
import pandas as pd
import streamlit as st


st.set_page_config(
    page_title="SeismoWatch Kivu Dashboard",
    page_icon="🌋",
    layout="wide",
)


@st.cache_resource
def initialize_oracle_client(client_lib_dir):
    if client_lib_dir:
        oracledb.init_oracle_client(lib_dir=client_lib_dir)


@st.cache_data(ttl=30)
def load_dashboard_data():
    client_lib_dir = os.environ.get("ORACLE_CLIENT_LIB_DIR")
    initialize_oracle_client(client_lib_dir)

    connection = oracledb.connect(
        user=os.environ["ORACLE_USER"],
        password=os.environ["ORACLE_PASSWORD"],
        dsn=os.environ["ORACLE_DSN"],
    )
    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT alert_id, usgs_event_id, event_time, magnitude, depth_km,
                       zone_name, level_name, nearest_place, distance_km, status,
                       created_at, closed_at
                FROM vw_alert_report
                ORDER BY event_time DESC
                """
            )
            columns = [column[0].lower() for column in cursor.description]
            alerts = pd.DataFrame(cursor.fetchall(), columns=columns)
            cursor.execute("SELECT COUNT(*) FROM seismic_event")
            event_count = cursor.fetchone()[0]
            cursor.execute("SELECT COUNT(*) FROM event_staging")
            staging_count = cursor.fetchone()[0]
            snapshot_time = datetime.now().astimezone().strftime("%Y-%m-%d %H:%M:%S %Z")
    finally:
        connection.close()

    if not alerts.empty:
        alerts["event_time"] = pd.to_datetime(alerts["event_time"], errors="coerce")
        alerts["created_at"] = pd.to_datetime(alerts["created_at"], errors="coerce")
        alerts["closed_at"] = pd.to_datetime(alerts["closed_at"], errors="coerce")
        alerts["magnitude"] = pd.to_numeric(alerts["magnitude"], errors="coerce")
        alerts["distance_km"] = pd.to_numeric(alerts["distance_km"], errors="coerce")
    dsn = os.environ["ORACLE_DSN"]
    pdb_name = dsn.rsplit("/", 1)[-1].split("?", 1)[0]
    return alerts, event_count, staging_count, pdb_name, snapshot_time


st.title("SeismoWatch Kivu")
st.caption("Earthquake monitoring, alert classification, and response overview")

try:
    alerts, event_count, staging_count, pdb_name, snapshot_time = load_dashboard_data()
except KeyError as exc:
    st.error(f"Missing database setting: {exc}. Configure the Oracle environment variables.")
    st.stop()
except oracledb.Error as exc:
    st.error(f"Could not connect to Oracle or read the dashboard views: {exc}")
    st.stop()

st.caption(f"Oracle PDB: `{pdb_name}` | Data snapshot: {snapshot_time}")

if alerts.empty:
    st.warning("No alert records are available in VW_ALERT_REPORT yet.")
    st.metric("Staged events", staging_count)
    st.metric("Registered events", event_count)
    st.stop()

min_event_date = alerts["event_time"].min().date()
max_event_date = alerts["event_time"].max().date()

st.sidebar.header("Filters")
date_range = st.sidebar.date_input(
    "Event date range",
    value=(min_event_date, max_event_date),
    min_value=min_event_date,
    max_value=max_event_date,
)
selected_levels = st.sidebar.multiselect(
    "Alert level",
    options=sorted(alerts["level_name"].dropna().unique()),
)
selected_statuses = st.sidebar.multiselect(
    "Alert status",
    options=sorted(alerts["status"].dropna().unique()),
)
selected_zones = st.sidebar.multiselect(
    "Zone",
    options=sorted(alerts["zone_name"].dropna().unique()),
)

filtered = alerts.copy()
if isinstance(date_range, tuple) and len(date_range) == 2:
    start_date, end_date = date_range
    event_dates = filtered["event_time"].dt.date
    filtered = filtered[event_dates.between(start_date, end_date)]
if selected_levels:
    filtered = filtered[filtered["level_name"].isin(selected_levels)]
if selected_statuses:
    filtered = filtered[filtered["status"].isin(selected_statuses)]
if selected_zones:
    filtered = filtered[filtered["zone_name"].isin(selected_zones)]

open_count = int(filtered["status"].isin(["OPEN", "ACKNOWLEDGED", "IN_PROGRESS"]).sum())
high_severity_count = int(filtered["level_name"].isin(["Orange", "Red"]).sum())
average_magnitude = filtered["magnitude"].mean()

metric_columns = st.columns(5)
metric_columns[0].metric("Registered events", f"{event_count:,}")
metric_columns[1].metric("Staged records", f"{staging_count:,}")
metric_columns[2].metric("Alerts in view", f"{len(filtered):,}")
metric_columns[3].metric("Active alerts", f"{open_count:,}")
metric_columns[4].metric(
    "Orange / Red",
    f"{high_severity_count:,}",
    help="High-severity alerts in the selected filters.",
)

chart_col, trend_col = st.columns(2)
with chart_col:
    st.subheader("Alerts by level")
    level_counts = (
        filtered.groupby("level_name")
        .size()
        .reindex(["Green", "Yellow", "Orange", "Red"], fill_value=0)
        .rename("Alerts")
    )
    st.bar_chart(level_counts)

with trend_col:
    st.subheader("Monthly alert trend")
    monthly_counts = (
        filtered.dropna(subset=["event_time"])
        .assign(month=lambda frame: frame["event_time"].dt.to_period("M").astype(str))
        .groupby("month")
        .size()
        .rename("Alerts")
    )
    st.line_chart(monthly_counts)

left, right = st.columns(2)
with left:
    st.subheader("Alerts by zone")
    zone_counts = (
        filtered.groupby("zone_name")
        .size()
        .sort_values(ascending=False)
        .rename("Alerts")
    )
    st.bar_chart(zone_counts)
with right:
    st.subheader("Magnitude summary")
    st.metric(
        "Average magnitude in view",
        f"{average_magnitude:.2f}" if pd.notna(average_magnitude) else "N/A",
    )
    st.caption("Alert thresholds are project demonstration rules, not official warnings.")

st.subheader("Alert records")
display_columns = [
    "event_time",
    "usgs_event_id",
    "magnitude",
    "depth_km",
    "level_name",
    "zone_name",
    "nearest_place",
    "distance_km",
    "status",
]
st.dataframe(
    filtered[display_columns].sort_values("event_time", ascending=False),
    use_container_width=True,
    hide_index=True,
)
st.caption("Dashboard data refreshes automatically after 30 seconds; reload the page to refresh sooner.")
