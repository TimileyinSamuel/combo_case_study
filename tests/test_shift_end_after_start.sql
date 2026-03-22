{{ config(severity = "warn") }}

-- To check that shifts have valid timestamps
select *
from {{ ref('stg_shifts') }}
where ends_at_utc <= starts_at_utc