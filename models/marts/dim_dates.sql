with days as (

    select unnest(generate_series(min(service_date), max(service_date) + 1, interval 1 day)) as day_at
    from {{ ref('stg_rail__stops') }}

)

select
    cast(day_at as date) as date_day,
    year(day_at) as calendar_year,
    quarter(day_at) as calendar_quarter,
    month(day_at) as month_number,
    strftime(day_at, '%b') as month_name,
    cast(date_trunc('month', day_at) as date) as month_start,
    isodow(day_at) as weekday_number,
    strftime(day_at, '%a') as weekday_name,
    isodow(day_at) >= 6 as is_weekend

from days
