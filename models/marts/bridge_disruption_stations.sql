with codes as (

    select
        disruption_id,
        trim(unnest(string_split(station_codes, ','))) as station_code

    from {{ ref('stg_rail__disruptions') }}

)

select distinct
    disruption_id,
    station_code

from codes
where station_code <> ''
