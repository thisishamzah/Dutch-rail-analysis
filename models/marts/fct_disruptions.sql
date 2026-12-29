select
    disruption_id,
    cause_group,
    cause,
    lines,
    started_at,
    cast(started_at as date) as date_day,
    ended_at,
    duration_minutes

from {{ ref('stg_rail__disruptions') }}
