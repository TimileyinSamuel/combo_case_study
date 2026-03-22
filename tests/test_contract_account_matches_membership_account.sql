{{ config(severity = "warn") }}

-- Ensures that a contract belongs to the same account as its membership.
-- Prevents employees from being linked to contracts in a different account,
-- which would lead to incorrect billing attribution.
select c.*
from {{ ref('stg_user_contracts') }} c
join {{ ref('stg_memberships') }} m
  on c.membership_id = m.membership_id
where c.account_id <> m.account_id