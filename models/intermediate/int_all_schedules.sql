with valid_shifts as (

    select
        cast(s.shift_id as {{ dbt.type_string() }}) as event_id,
        'shift' as event_type,
        s.user_contract_id,
        s.account_id,
        s.starts_at_utc,
        s.ends_at_utc,
        cast(s.starts_at_utc as date) as activity_date,
        cast({{ dbt.date_trunc('week', 's.starts_at_utc') }} as date) as week_start
    from {{ ref('stg_shifts') }} s
    inner join {{ ref('stg_user_contracts') }} c
        on s.user_contract_id = c.user_contract_id

),

valid_rests as (

    select
        cast(r.rest_id as {{ dbt.type_string() }}) as event_id,
        'rest' as event_type,
        r.user_contract_id,
        r.account_id,
        r.starts_at_utc,
        r.ends_at_utc,
        cast(r.starts_at_utc as date) as activity_date,
        cast({{ dbt.date_trunc('week', 'r.starts_at_utc') }} as date) as week_start
    from {{ ref('stg_rests') }} r
    inner join {{ ref('stg_user_contracts') }} c
        on r.user_contract_id = c.user_contract_id

)

select * from valid_shifts
union all
select * from valid_rests