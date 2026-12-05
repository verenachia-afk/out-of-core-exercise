with ranked_trips as (
    select
        *,
        row_number() over (
            partition by trip_id
            order by updated_at desc
        ) as trip_id_rank
    from {{ ref('stg_trips') }}
)

select
    trip_id,
    VendorID,
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    payment_type,
    total_amount,
    case
        when trip_id is null
          or VendorID is null
          or tpep_pickup_datetime is null
          or tpep_dropoff_datetime is null
          or total_amount is null
            then 'R1'
        when trip_id_rank > 1 then 'R2'
        when not coalesce(
            total_amount between 0 and 1000
            and trip_distance between 0 and 200
            and passenger_count between 0 and 9
            and tpep_dropoff_datetime >= tpep_pickup_datetime,
            false
        )
            then 'R3'
        when not coalesce(
            VendorID in (1, 2)
            and payment_type between 1 and 6,
            false
        )
            then 'R4'
    end as invalid_rule
from ranked_trips
