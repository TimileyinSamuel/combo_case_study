with account_weekly as (

    select
        account_id,
        week_start,
        count(case when is_billable_location = true then 1 end) as billable_locations,
        sum(case when is_billable_location = true then billable_employee_count else 0 end) as billable_employees,
        sum(total_location_revenue) as expected_weekly_revenue
    from {{ ref('fct_location_revenue_weekly') }}
    group by account_id, week_start

)

select *
from account_weekly