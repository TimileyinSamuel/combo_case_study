select
    cast(id as varchar) as user_contract_id,
    cast(membership_id as varchar) as membership_id,
    cast(location_id as varchar) as location_id,
    cast(account_id as varchar) as account_id,

    case
        when regexp_matches(trim(cast(contract_start as varchar)), '^\d{4}-\d{2}-\d{2}$')
            then cast(trim(cast(contract_start as varchar)) as date)
        when regexp_matches(trim(cast(contract_start as varchar)), '^\d{2}/\d{2}/\d{4}$')
            then strptime(trim(cast(contract_start as varchar)), '%d/%m/%Y')::date
        else null
    end as contract_start,

    case
        when contract_end is null then null
        when regexp_matches(trim(cast(contract_end as varchar)), '^\d{4}-\d{2}-\d{2}$')
            then cast(trim(cast(contract_end as varchar)) as date)
        when regexp_matches(trim(cast(contract_end as varchar)), '^\d{2}/\d{2}/\d{4}$')
            then strptime(trim(cast(contract_end as varchar)), '%d/%m/%Y')::date
        else null
    end as contract_end,

    lower(trim(cast(contract_type as varchar))) as contract_type,

    case
        when contract_time is null then null
        else cast(
            replace(
                replace(lower(trim(cast(contract_time as varchar))), 'h', ''),
                ',', '.'
            ) as double
        )
    end as contract_time

from {{ source('raw', 'user_contracts') }}