with stops as (

    select
        *,
        coalesce(arrival_at, departure_at) as planned_at_tz,
        coalesce(is_arrival_cancelled, is_departure_cancelled) as is_cancelled

    from {{ ref('stg_rail__stops') }}

),

final as (

    select
        stop_id,
        service_id,
        station_code,
        service_date,
        planned_at_tz at time zone 'Europe/Amsterdam' as planned_at,
        date_trunc('hour', planned_at_tz at time zone 'UTC') as hour_utc,
        company,
        service_type,
        is_cancelled,
        case when not is_cancelled then coalesce(arrival_delay, departure_delay) end as delay_minutes

    from stops

)

select
    *,
    coalesce(delay_minutes >= 5, false) as is_delayed

from final
