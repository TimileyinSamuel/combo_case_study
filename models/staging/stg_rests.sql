select
    cast(id as varchar) as rest_id,
    cast(user_contract_id as varchar) as user_contract_id,
    cast(account_id as varchar) as account_id,
    cast(starts_at as timestamp) as starts_at_utc,
    cast(ends_at as timestamp) as ends_at_utc,
    lower(trim(cast(rest_type as varchar))) as rest_type
from {{ source('raw', 'rests') }}