with contract_activity as (

    select
        a.account_id,
        a.week_start,
        c.membership_id,
        a.user_contract_id,
        c.location_id,
        a.active_days_in_week
    from {{ ref('int_employee_activity_weekly') }} a
    inner join {{ ref('stg_user_contracts') }} c
        on a.user_contract_id = c.user_contract_id
       and a.account_id = c.account_id
    inner join {{ ref('stg_memberships') }} m
        on c.membership_id = m.membership_id
       and c.account_id = m.account_id

),

deduplicated as (

    select
        account_id,
        week_start,
        membership_id,
        location_id,
        min(user_contract_id) as user_contract_id,
        max(active_days_in_week) as active_days_in_week,
        1 as is_billable_employee
    from contract_activity
    group by account_id, week_start, membership_id, location_id

)

select *
from deduplicated