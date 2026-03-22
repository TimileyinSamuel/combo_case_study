-- billing_sanity_checks.sql
-- Purpose: End-to-end validation queries used to confirm that the intermediate
-- and mart models behave as expected before answering the business questions.
-- Each query should ideally return 0.


-- 1) int_employee_activity_daily should have one row per contract per day.
select
    user_contract_id,
    activity_date,
    count(*) as row_count
from {{ ref('int_employee_activity_daily') }}
group by 1, 2
having count(*) > 1;

-- 2) int_employee_activity_weekly should have one row per contract per week.
select
    user_contract_id,
    week_start,
    count(*) as row_count
from {{ ref('int_employee_activity_weekly') }}
group by 1, 2
having count(*) > 1;

-- 3) int_billable_employees_weekly should have one row per employee, location,
-- and week. This ensures employees are not double-counted for billing.
select
    membership_id,
    location_id,
    week_start,
    count(*) as row_count
from {{ ref('int_billable_employees_weekly') }}
group by 1, 2, 3
having count(*) > 1;

-- 4) int_location_metrics_weekly should have one row per location per week.
select
    location_id,
    week_start,
    count(*) as row_count
from {{ ref('int_location_metrics_weekly') }}
group by 1, 2
having count(*) > 1;


-- 5) fct_account_billing_weekly should have one row per account per week.
select
    account_id,
    week_start,
    count(*) as row_count
from {{ ref('fct_account_billing_weekly') }}
group by 1, 2
having count(*) > 1;


-- 6) Weekly active days should match the number of daily activity rows rolled
-- up from int_employee_activity_daily.
with daily as (
    select
        user_contract_id,
        week_start,
        count(*) as expected_active_days
    from {{ ref('int_employee_activity_daily') }}
    group by 1, 2
)
select
    w.user_contract_id,
    w.week_start,
    w.active_days_in_week,
    d.expected_active_days
from {{ ref('int_employee_activity_weekly') }} w
join daily d
  on w.user_contract_id = d.user_contract_id
 and w.week_start = d.week_start
where w.active_days_in_week <> d.expected_active_days;


-- 7) Location employee counts should match the distinct billable employees
-- observed in int_billable_employees_weekly.
with expected as (
    select
        account_id,
        location_id,
        week_start,
        count(distinct membership_id) as expected_employee_count
    from {{ ref('int_billable_employees_weekly') }}
    group by 1, 2, 3
)
select
    l.account_id,
    l.location_id,
    l.week_start,
    l.billable_employee_count,
    e.expected_employee_count
from {{ ref('int_location_metrics_weekly') }} l
join expected e
  on l.account_id = e.account_id
 and l.location_id = e.location_id
 and l.week_start = e.week_start
where l.billable_employee_count <> e.expected_employee_count;

-- 8) Account-level metrics should match the rollup of location-level revenue.
-- This validates the final aggregation logic in fct_account_billing_weekly.
with expected as (
    select
        account_id,
        week_start,
        count(case when is_billable_location = true then 1 end) as expected_billable_locations,
        sum(case when is_billable_location = true then billable_employee_count else 0 end) as expected_billable_employees,
        sum(total_location_revenue) as expected_revenue
    from {{ ref('fct_location_revenue_weekly') }}
    group by 1, 2
)
select
    a.account_id,
    a.week_start,
    a.billable_locations,
    e.expected_billable_locations,
    a.billable_employees,
    e.expected_billable_employees,
    a.expected_weekly_revenue,
    e.expected_revenue
from {{ ref('fct_account_billing_weekly') }} a
join expected e
  on a.account_id = e.account_id
 and a.week_start = e.week_start
where a.billable_locations <> e.expected_billable_locations
   or a.billable_employees <> e.expected_billable_employees
   or a.expected_weekly_revenue <> e.expected_revenue;

-- 9) Non-billable locations should never generate revenue.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = false
  and total_location_revenue <> 0;

-- 10) Micro locations should always use the 60 base price when billable.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and location_size = 'micro'
  and base_price <> 60;

-- 11) Small locations should always use the 80 base price when billable.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and location_size = 'small'
  and base_price <> 80;

-- 12) Large locations should always use the 216 base price when billable.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and location_size = 'large'
  and base_price <> 216;

-- 13) The first 6 employees are included in the base price, so locations with
-- 6 or fewer billable employees should have no extra employee cost.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and billable_employee_count <= 6
  and extra_employee_cost <> 0;

-- 14) For locations with 7 to 39 employees, the charged employees in the
-- first extra band should equal billable_employee_count - 6.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and billable_employee_count between 7 and 39
  and employees_in_7_39_band <> billable_employee_count - 6;

-- 15) For locations with 40+ employees, the first extra band should be capped
-- at 33 employees and the second band should contain the remaining employees.
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = true
  and billable_employee_count >= 40
  and (
        employees_in_7_39_band <> 33
        or employees_in_40_plus_band <> billable_employee_count - 39
      );

-- 16) Total location revenue should equal base price plus extra employee cost.
select *
from {{ ref('fct_location_revenue_weekly') }}
where total_location_revenue <> base_price + extra_employee_cost;

-- 17) A location cannot be both archived and billable at the same time.
select *
from {{ ref('int_location_metrics_weekly') }}
where is_billable_location = true
  and is_archived = true;

-- 18) Final account-level billing outputs should never contain negative values.
select *
from {{ ref('fct_account_billing_weekly') }}
where billable_locations < 0
   or billable_employees < 0
   or expected_weekly_revenue < 0;