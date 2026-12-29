-- normal shares without a disruption, for the same station, month, hour and part of the week
with normal as (

    select
        station_code,
        month(date_day) as month_number,
        isodow(date_day) >= 6 as is_weekend,
        hour_of_day,
        sum(delayed_trains) / nullif(sum(planned_trains - cancelled_trains), 0) as share_delayed,
        sum(cancelled_trains) / sum(planned_trains) as share_cancelled

    from {{ ref('fct_station_hours') }}
    where not is_disrupted
    group by all

),

periods as (

    select
        disruptions.disruption_id,
        hours.planned_trains,
        hours.cancelled_trains,
        hours.delayed_trains,
        (hours.planned_trains - hours.cancelled_trains) * normal.share_delayed as normal_delayed_trains,
        hours.planned_trains * normal.share_cancelled as normal_cancelled_trains,

        case
            when hours.hour_at < date_trunc('hour', disruptions.started_at) then 'Before'
            when hours.hour_at <= disruptions.ended_at then 'During'
            else 'After'
        end as period

    from {{ ref('fct_disruptions') }} as disruptions
    inner join {{ ref('bridge_disruption_stations') }} as stations
        on disruptions.disruption_id = stations.disruption_id
    inner join {{ ref('fct_station_hours') }} as hours
        on stations.station_code = hours.station_code
        and hours.hour_at >= date_trunc('hour', disruptions.started_at) - interval 2 hour
        and hours.hour_at <= disruptions.ended_at + interval 2 hour
    left join normal
        on hours.station_code = normal.station_code
        and month(hours.date_day) = normal.month_number
        and (isodow(hours.date_day) >= 6) = normal.is_weekend
        and hours.hour_of_day = normal.hour_of_day
    where disruptions.duration_minutes <= 1440 -- longer ones are mostly planned work

)

select
    disruption_id,
    period,
    case period when 'Before' then 1 when 'During' then 2 else 3 end as period_order,
    cast(sum(planned_trains) as bigint) as planned_trains,
    cast(sum(cancelled_trains) as bigint) as cancelled_trains,
    cast(sum(delayed_trains) as bigint) as delayed_trains,
    sum(normal_delayed_trains) as normal_delayed_trains,
    sum(normal_cancelled_trains) as normal_cancelled_trains

from periods
group by disruption_id, period
