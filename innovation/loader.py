import csv
import os
from pathlib import Path
import oracledb

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw" / "query.csv"


def get_connection():
    client_lib_dir = os.environ.get("ORACLE_CLIENT_LIB_DIR")
    if client_lib_dir:
        oracledb.init_oracle_client(lib_dir=client_lib_dir)

    return oracledb.connect(
        user=os.environ["ORACLE_USER"],
        password=os.environ["ORACLE_PASSWORD"],
        dsn=os.environ["ORACLE_DSN"],
    )


def load_staging(limit=835):
    with get_connection() as connection:
        with connection.cursor() as cursor:
            inserted = 0
            with RAW.open("r", encoding="utf-8", newline="") as source:
                for row in csv.DictReader(source):
                    cursor.execute(
                        "INSERT INTO event_staging "
                        "(usgs_event_id,event_time,latitude,longitude,depth_km,magnitude,mag_type,place_text) "
                        "SELECT :1,:2,:3,:4,:5,:6,:7,:8 FROM dual "
                        "WHERE NOT EXISTS "
                        "(SELECT 1 FROM event_staging WHERE usgs_event_id = :1)",
                        (row["id"], row["time"], row["latitude"], row["longitude"],
                         row["depth"], row["mag"], row["magType"], row["place"]),
                    )
                    inserted += cursor.rowcount
                    if inserted >= limit:
                        break
            connection.commit()
    return inserted


if __name__ == "__main__":
    print(f"Loaded {load_staging()} rows into EVENT_STAGING")
