with stations as (

    select * from {{ ref('stg_rail__stations') }}

),

-- stations that opened after the station list was made
new_stations as (

    select
        station_code,
        any_value(station_name) as station_name

    from {{ ref('stg_rail__stops') }}
    where station_code not in (select station_code from stations)
    group by station_code

),

nearest_weather as (

    select
        stations.station_code,
        arg_min(
            weather.weather_station_id,
            power(stations.latitude - weather.latitude, 2)
            + power((stations.longitude - weather.longitude) * cos(radians(52)), 2)
        ) as weather_station_id

    from stations
    cross join {{ ref('stg_knmi__weather_stations') }} as weather
    where stations.country = 'NL'
    group by stations.station_code

)

select
    stations.station_code,
    stations.station_name,
    stations.country,
    stations.station_type,
    stations.station_type in ('megastation', 'knooppuntIntercitystation', 'intercitystation') as is_intercity,
    stations.latitude,
    stations.longitude,
    nearest_weather.weather_station_id

from stations
left join nearest_weather on stations.station_code = nearest_weather.station_code

union all by name

select * from new_stations
