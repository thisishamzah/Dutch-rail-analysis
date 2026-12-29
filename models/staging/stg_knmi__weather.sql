select
    cast("STN" as integer) as weather_station_id,

    -- hour 1 runs from 0:00 to 1:00 UTC
    strptime("YYYYMMDD", '%Y%m%d') + (cast("HH" as integer) - 1) * interval 1 hour as hour_utc,

    cast("T" as integer) / 10 as temperature_c,
    greatest(cast("RH" as integer), 0) / 10 as rain_mm, -- -1 means less than 0.05 mm
    cast("FX" as integer) / 10 * 3.6 as wind_gust_kmh,
    cast("S" as integer) = 1 as is_snow

from {{ source('knmi', 'weather') }}
