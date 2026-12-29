-- How many trains are delayed or cancelled in each kind of weather?
-- when_dry: dry hours at the same station, in the same month, hour and part of the week
with hours as (

    select
        *,
        month(date_day) as month_number,
        isodow(date_day) >= 6 as is_weekend

    from {{ ref('fct_station_hours') }}
    where weather_type <> 'Unknown'

),

dry as (

    select
        station_code,
        month_number,
        is_weekend,
        hour_of_day,
        sum(delayed_trains) / nullif(sum(planned_trains - cancelled_trains), 0) as share_delayed,
        sum(cancelled_trains) / sum(planned_trains) as share_cancelled

    from hours
    where weather_type = 'Dry'
    group by all

)

select
    hours.weather_type,
    count(distinct hours.date_day) as days,
    round(sum(hours.delayed_trains) / sum(hours.planned_trains - hours.cancelled_trains), 3) as share_delayed,
    round(
        sum((hours.planned_trains - hours.cancelled_trains) * dry.share_delayed)
        / sum(hours.planned_trains - hours.cancelled_trains), 3
    ) as delayed_when_dry,
    round(sum(hours.cancelled_trains) / sum(hours.planned_trains), 3) as share_cancelled,
    round(sum(hours.planned_trains * dry.share_cancelled) / sum(hours.planned_trains), 3) as cancelled_when_dry

from hours
left join dry using (station_code, month_number, is_weekend, hour_of_day)
group by hours.weather_type
order by share_delayed desc
