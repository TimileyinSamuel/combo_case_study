{{ config(severity='warn') }}

-- Ensures that shifts and rests occur during the contract period.
-- Prevents activity from making an employee billable before the contract starts
-- or after it ends.

with events as (

    select
        'shift' as event_type,
        shift_id as event_id,
        user_contract_id,
        starts_at_utc
    from {{ ref('stg_shifts') }}

    union all

    select
        'rest' as event_type,
        rest_id as event_id,
        user_contract_id,
        starts_at_utc
    from {{ ref('stg_rests') }}

)

select
    e.*,
    c.contract_start,
    c.contract_end
from events e
join {{ ref('stg_user_contracts') }} c
  on e.user_contract_id = c.user_contract_id
where e.starts_at_utc < c.contract_start
   or (
        c.contract_end is not null
    and e.starts_at_utc > c.contract_end
   )