select
    weather_station_id,
    hour_utc,
    hour_utc at time zone 'UTC' at time zone 'Europe/Amsterdam' as hour_at,
    temperature_c,
    rain_mm,
    wind_gust_kmh,
    is_snow

from {{ ref('stg_knmi__weather') }}
