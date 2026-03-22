{{ config(severity = "warn") }}

-- Ensures that rest events are recorded under the same account as their contract.
-- Since rests count toward billable activity, mismatches would distort billing.
select r.*
from {{ ref('stg_rests') }} r
join {{ ref('stg_user_contracts') }} c
  on r.user_contract_id = c.user_contract_id
where r.account_id <> c.account_id