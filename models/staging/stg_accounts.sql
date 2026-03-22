select
    cast(id as varchar) as account_id,
    cast(name as varchar) as account_name,
    cast(created_at as timestamp) as created_at,
    cast(time_zone as varchar) as time_zone,
    cast(country as varchar) as country
from {{ source('raw', 'accounts') }}