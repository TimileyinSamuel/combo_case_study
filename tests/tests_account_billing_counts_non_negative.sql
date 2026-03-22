-- To check and ensure that counts should not be negative
select *
from {{ ref('fct_account_billing_weekly') }}
where billable_locations < 0
   or billable_employees < 0