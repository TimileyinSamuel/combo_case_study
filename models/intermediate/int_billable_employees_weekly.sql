with billable_employees as (

    select
        a.account_id,
        a.week_start,
        c.membership_id,
        a.user_contract_id,
        c.location_id,
        a.active_days_in_week,
        1 as is_billable_employee
    from {{ ref('int_employee_activity_weekly') }} a
    inner join {{ ref('stg_user_contracts') }} c
        on a.user_contract_id = c.user_contract_id
       and a.account_id = c.account_id
    inner join {{ ref('stg_memberships') }} m
        on c.membership_id = m.membership_id
       and c.account_id = m.account_id

)

select *
from billable_employees