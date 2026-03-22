with weekly_activity as (

    select
        user_contract_id,
        account_id,
        week_start,
        count(*) as active_days_in_week,
        1 as had_activity_in_week
    from {{ ref('int_employee_activity_daily') }}
    group by user_contract_id, account_id, week_start

)

select *
from weekly_activity