-- To ensure and check that non-billable locations have zero revenue
select *
from {{ ref('fct_location_revenue_weekly') }}
where is_billable_location = false
  and total_location_revenue <> 0