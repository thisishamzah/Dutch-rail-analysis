with trains as (

    select
        station_code,
        hour_utc,
        date_trunc('hour', min(planned_at)) as hour_at,
        count(*) as planned_trains,
        count(*) filter (where is_cancelled) as cancelled_trains,
        count(*) filter (where is_delayed) as delayed_trains,
        cast(coalesce(sum(delay_minutes), 0) as bigint) as total_delay_minutes

    from {{ ref('fct_stops') }}
    group by station_code, hour_utc

),

disrupted_hours as (

    select distinct
        stations.station_code,
        unnest(generate_series(
            date_trunc('hour', disruptions.started_at),
            coalesce(disruptions.ended_at, disruptions.started_at),
            interval 1 hour
        )) as hour_at

    from {{ ref('fct_disruptions') }} as disruptions
    inner join {{ ref('bridge_disruption_stations') }} as stations
        on disruptions.disruption_id = stations.disruption_id

)

select
    trains.station_code,
    trains.hour_utc,
    trains.hour_at,
    cast(trains.hour_at as date) as date_day,
    hour(trains.hour_at) as hour_of_day,
    trains.planned_trains,
    trains.cancelled_trains,
    trains.delayed_trains,
    trains.total_delay_minutes,
    disrupted_hours.station_code is not null as is_disrupted,
    weather.temperature_c,
    weather.rain_mm,
    weather.wind_gust_kmh,

    case
        when weather.temperature_c is null or weather.rain_mm is null then 'Unknown'
        when weather.is_snow then 'Snow'
        when weather.wind_gust_kmh >= 75 then 'Strong gusts'
        when weather.temperature_c >= 30 then 'Heat'
        when weather.temperature_c <= -5 then 'Severe frost'
        when weather.rain_mm >= 5 then 'Heavy rain'
        when weather.rain_mm >= 0.5 then 'Rain'
        else 'Dry'
    end as weather_type

from trains
left join disrupted_hours
    on trains.station_code = disrupted_hours.station_code
    and trains.hour_at = disrupted_hours.hour_at
left join {{ ref('dim_stations') }} as stations
    on trains.station_code = stations.station_code
left join {{ ref('fct_weather_hourly') }} as weather
    on stations.weather_station_id = weather.weather_station_id
    and trains.hour_utc = weather.hour_utc
