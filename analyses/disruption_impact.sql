-- What happens to trains at the affected stations before, during and after a disruption?
-- normal: the same station, month, hour and part of the week without a disruption
select
    coalesce(disruptions.cause_group, 'all') as cause_group,
    impact.period,
    round(sum(impact.delayed_trains) / sum(impact.planned_trains - impact.cancelled_trains), 3) as share_delayed,
    round(sum(impact.normal_delayed_trains) / sum(impact.planned_trains - impact.cancelled_trains), 3) as normal_delayed,
    round(sum(impact.cancelled_trains) / sum(impact.planned_trains), 3) as share_cancelled,
    round(sum(impact.normal_cancelled_trains) / sum(impact.planned_trains), 3) as normal_cancelled

from {{ ref('fct_disruption_impact') }} as impact
inner join {{ ref('fct_disruptions') }} as disruptions on impact.disruption_id = disruptions.disruption_id
group by grouping sets ((disruptions.cause_group, impact.period, impact.period_order), (impact.period, impact.period_order))
order by disruptions.cause_group nulls first, impact.period_order
