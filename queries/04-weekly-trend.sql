-- Business question: is ticket volume and CSAT improving or getting worse
-- week by week? lag() gives the change versus the previous week.
-- The first week has no previous week, so its change is null.

with weekly as (
  select
    date_trunc('week', created_at)::date as week_start,
    count(*) as tickets,
    round(avg(csat_score), 2) as avg_csat,
    round(avg(first_response_minutes), 1) as avg_first_response
  from support_analytics.tickets
  group by 1
)
select
  week_start,
  tickets,
  tickets - lag(tickets) over (order by week_start) as tickets_change_vs_prev_week,
  avg_csat,
  avg_first_response
from weekly
order by week_start;
