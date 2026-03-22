-- To check and ensure that revenue should not be negative
select *
from {{ ref('fct_account_billing_weekly') }}
where expected_weekly_revenue < 0