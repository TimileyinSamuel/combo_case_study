select
    cast(id as varchar) as membership_id,
    cast(user_id as varchar) as user_id,
    cast(account_id as varchar) as account_id,

    case
        when lower(trim(cast(active as varchar))) in ('true', '1', 'yes') then true
        when lower(trim(cast(active as varchar))) in ('false', '0', 'no') then false
        else null
    end as is_active,

    lower(trim(cast(role as varchar))) as role,
    cast(firstname as varchar) as first_name,
    cast(lastname as varchar) as last_name

from {{ source('raw', 'memberships') }}