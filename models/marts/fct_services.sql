with stops as (

    select * from {{ ref('fct_stops') }}

)

select
    service_id,
    any_value(service_date) as service_date,
    any_value(company) as company,
    any_value(service_type) as service_type,
    arg_min(station_code, planned_at) as first_station_code,
    arg_max(station_code, planned_at) as last_station_code,
    count(*) as stops,
    count(*) filter (where is_cancelled) as cancelled_stops,
    bool_and(is_cancelled) as is_cancelled,
    bool_or(is_cancelled) and not bool_and(is_cancelled) as is_partly_cancelled,
    max(delay_minutes) as max_delay_minutes,
    max_by(delay_minutes, planned_at) as final_delay_minutes

from stops
group by service_id
