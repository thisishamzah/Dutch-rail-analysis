select
    upper(code) as station_code,
    name_long as station_name,
    country,
    type as station_type,
    cast(geo_lat as double) as latitude,
    cast(geo_lng as double) as longitude

from {{ source('rail', 'stations') }}
