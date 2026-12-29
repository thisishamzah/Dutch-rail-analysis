-- When are trains late, on weekdays and in the weekend?
select
    hours.hour_of_day,
    round(
        sum(hours.delayed_trains) filter (where not dates.is_weekend)
        / sum(hours.planned_trains - hours.cancelled_trains) filter (where not dates.is_weekend), 3
    ) as delayed_weekday,
    round(
        sum(hours.delayed_trains) filter (where dates.is_weekend)
        / sum(hours.planned_trains - hours.cancelled_trains) filter (where dates.is_weekend), 3
    ) as delayed_weekend

from {{ ref('fct_station_hours') }} as hours
inner join {{ ref('dim_dates') }} as dates on hours.date_day = dates.date_day
group by hours.hour_of_day
order by hours.hour_of_day
