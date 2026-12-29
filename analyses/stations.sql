-- Which Dutch stations have the most delays?
select
    stations.station_name,
    stations.is_intercity,
    sum(hours.planned_trains) as trains,
    round(sum(hours.delayed_trains) / sum(hours.planned_trains - hours.cancelled_trains), 3) as share_delayed,
    round(sum(hours.cancelled_trains) / sum(hours.planned_trains), 3) as share_cancelled

from {{ ref('fct_station_hours') }} as hours
inner join {{ ref('dim_stations') }} as stations on hours.station_code = stations.station_code
where stations.country = 'NL'
group by stations.station_name, stations.is_intercity
having sum(hours.planned_trains) >= 10000
order by share_delayed desc, station_name
