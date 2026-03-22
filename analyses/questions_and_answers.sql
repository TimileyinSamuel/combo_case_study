-- Question 1
-- What is the number of billable locations and billable employees per week for each account?
select
    account_id,
    week_start,
    billable_locations,
    billable_employees
from {{ ref('fct_account_billing_weekly') }}
order by account_id, week_start

-- Question 2
-- What is the expected weekly revenue per account under the new pricing model?
select
    account_id,
    week_start,
    expected_weekly_revenue
from {{ ref('fct_account_billing_weekly') }}
order by account_id, week_start

-- Both questions can be answered together using this query
select
    account_id,
    week_start,
    billable_locations,
    billable_employees,
    expected_weekly_revenue
from {{ ref('fct_account_billing_weekly') }}
order by account_id, week_start

-- This question can also be answered by joining account names to the output
select
    a.account_name,
    f.account_id,
    f.week_start,
    f.billable_locations,
    f.billable_employees,
    f.expected_weekly_revenue
from {{ ref('fct_account_billing_weekly') }} f
left join {{ ref('stg_accounts') }} a
  on f.account_id = a.account_id
order by a.account_name, f.week_start