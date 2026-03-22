with daily_activity as (

    select
        user_contract_id,
        account_id,
        activity_date,
        week_start,
        count(*) as schedule_count,
        1 as had_activity
    from {{ ref('int_all_schedules') }}
    group by user_contract_id, account_id, activity_date, week_start

)

select *
from daily_activity