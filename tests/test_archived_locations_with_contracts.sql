{{ config(severity='warn') }}

-- Flags contracts linked to archived locations.
-- Archived locations are non-billable, so these records may affect billing outputs
-- or indicate outdated assignments.

select
    c.*,
    l.is_archived
from {{ ref('stg_user_contracts') }} c
join {{ ref('stg_locations') }} l
  on c.location_id = l.location_id
where l.is_archived = true