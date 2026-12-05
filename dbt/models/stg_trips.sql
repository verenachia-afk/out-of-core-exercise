-- Typed view of the raw trips. A value that does not parse becomes null.
select
    nullif(trip_id, '') as trip_id,
    try_cast(updated_at as timestamp) as updated_at,
    try_cast(VendorID as integer) as VendorID,
    try_cast(tpep_pickup_datetime as timestamp) as tpep_pickup_datetime,
    try_cast(tpep_dropoff_datetime as timestamp) as tpep_dropoff_datetime,
    try_cast(passenger_count as integer) as passenger_count,
    try_cast(trip_distance as double) as trip_distance,
    try_cast(payment_type as integer) as payment_type,
    try_cast(total_amount as decimal(12, 2)) as total_amount
from {{ source('raw', 'trips') }}
