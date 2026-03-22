{{ config(severity = "warn") }}

-- To check whether contracts do not end before they start
select *
from {{ ref('stg_user_contracts') }}
where contract_end is not null
  and contract_end < contract_start