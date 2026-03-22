{{ config(severity = "warn") }}

-- To check that rests have valid timestamps
select *
from {{ ref('stg_rests') }}
where ends_at_utc <= starts_at_utc