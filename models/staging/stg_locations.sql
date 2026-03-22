select
    cast(id as varchar) as location_id,
    cast(name as varchar) as location_name,
    cast(account_id as varchar) as account_id,

    case
        when lower(trim(cast(archived as varchar))) in ('true', '1', 'yes') then true
        when lower(trim(cast(archived as varchar))) in ('false', '0', 'no') then false
        else null
    end as is_archived,

    cast(city as varchar) as city,
    cast(zipcode as varchar) as zipcode,
    cast(country as varchar) as country
from {{ source('raw', 'locations') }}