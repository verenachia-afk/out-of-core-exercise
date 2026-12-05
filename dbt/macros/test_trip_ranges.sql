{% test trip_ranges(model) %}

select *
from {{ model }}
where not coalesce(
    total_amount between 0 and 1000
    and trip_distance between 0 and 200
    and passenger_count between 0 and 9
    and tpep_dropoff_datetime >= tpep_pickup_datetime,
    false
)

{% endtest %}
