{{ config(severity = "warn") }}

-- Ensures that shifts are recorded under the same account as their contract.
-- Prevents activity from being attributed to the wrong account in billing calculations.

select s.*
from {{ ref('stg_shifts') }} s
join {{ ref('stg_user_contracts') }} c
  on s.user_contract_id = c.user_contract_id
where s.account_id <> c.account_id