-- Business question: which categories breach a 60-minute first-response SLA
-- most, and what is the p90 response time?
-- Breach rate was a real metric I used at Wolt. On this data the worst
-- categories were account and refund.

select
  category,
  channel,
  count(*) as tickets,
  count(*) filter (where first_response_minutes > 60) as sla_breaches,
  round(
    100.0 * count(*) filter (where first_response_minutes > 60) / count(*),
    1
  ) as breach_rate_pct,
  round(
    percentile_cont(0.9) within group (order by first_response_minutes)::numeric,
    1
  ) as p90_first_response_minutes
from support_analytics.tickets
group by category, channel
order by breach_rate_pct desc;
