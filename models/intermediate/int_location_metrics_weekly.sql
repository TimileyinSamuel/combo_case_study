with location_employee_counts as (

    select
        account_id,
        location_id,
        week_start,
        count(distinct membership_id) as billable_employee_count
    from {{ ref('int_billable_employees_weekly') }}
    group by account_id, location_id, week_start

),

location_enriched as (

    select
        lec.account_id,
        lec.location_id,
        lec.week_start,
        lec.billable_employee_count,
        l.is_archived,
        case
            when l.is_archived = false then true
            else false
        end as is_billable_location,
        case
            when lec.billable_employee_count between 0 and 5 then 'micro'
            when lec.billable_employee_count between 6 and 39 then 'small'
            else 'large'
        end as location_size
    from location_employee_counts lec
    inner join {{ ref('stg_locations') }} l
        on lec.location_id = l.location_id
       and lec.account_id = l.account_id

)

select *
from location_enriched