-- How do the companies and train types compare at the last stop?
select
    company,
    service_type,
    count(*) as trains,
    round(avg(cast(final_delay_minutes >= 5 as integer)), 3) as share_delayed,
    round(avg(cast(is_cancelled as integer)), 3) as share_cancelled,
    round(avg(cast(is_partly_cancelled as integer)), 3) as share_partly_cancelled

from {{ ref('fct_services') }}
group by company, service_type
having count(*) >= 1000
order by trains desc
