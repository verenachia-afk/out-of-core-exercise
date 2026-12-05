"""Daily revenue: one row per pickup date and VendorID, from valid_trips.

DuckDB aggregates the rows and writes the result directly to CSV without materializing
the trips in Python memory.
"""

import os

import duckdb

os.makedirs("output", exist_ok=True)

con = duckdb.connect(
    os.environ.get("DUCKDB_PATH", "data/trips.duckdb"),
    read_only=True,
    config={
        "memory_limit": "500MB",
        "threads": "2",
        "temp_directory": "/tmp/duckdb-spill",
    },
)
# dbt views read the raw data through this attachment.
con.execute(f"attach '{os.environ.get('RAW_DUCKDB_PATH', 'data/raw.duckdb')}' as loaded (read_only)")
con.execute(
    """
    copy (
        select
            cast(tpep_pickup_datetime as date) as pickup_date,
            VendorID,
            count(*) as trips,
            round(sum(total_amount), 2) as total_amount,
            round(sum(trip_distance), 2) as trip_distance
        from valid_trips
        group by pickup_date, VendorID
        order by pickup_date, VendorID
    )
    to 'output/daily_revenue.csv' (header, delimiter ',')
    """
)
con.close()
