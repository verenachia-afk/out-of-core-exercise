select
    trip_id,
    VendorID,
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    payment_type,
    total_amount
from {{ ref('classified_trips') }}
where invalid_rule is null
