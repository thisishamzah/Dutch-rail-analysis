select
    weather_station_id,
    name as weather_station_name,
    latitude,
    longitude

from {{ source('knmi', 'weather_stations') }}
