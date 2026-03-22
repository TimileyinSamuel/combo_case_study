{{ config(severity = "warn") }}

-- Ensures that a contract and its associated location belong to the same account.
-- This is critical because billing is calculated per location within an account.
select c.*
from {{ ref('stg_user_contracts') }} c
join {{ ref('stg_locations') }} l
  on c.location_id = l.location_id
where c.account_id <> l.account_id