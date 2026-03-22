-- To check and ensure that revenue should never be negative
select *
from {{ ref('fct_location_revenue_weekly') }}
where total_location_revenue < 0
   or base_price < 0
   or extra_employee_cost < 0