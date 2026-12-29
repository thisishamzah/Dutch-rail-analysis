select
    cast(rdt_id as bigint) as disruption_id,
    rdt_lines as lines,
    upper(rdt_station_codes) as station_codes,
    statistical_cause_en as cause,
    cause_group,
    cast(left(start_time, 19) as timestamp) as started_at,
    cast(left(end_time, 19) as timestamp) as ended_at,
    cast(cast(duration_minutes as double) as integer) as duration_minutes

from {{ source('rail', 'disruptions') }}
