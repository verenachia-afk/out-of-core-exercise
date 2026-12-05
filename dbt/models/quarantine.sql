select trip_id, invalid_rule as rule
from {{ ref('classified_trips') }}
where invalid_rule is not null
