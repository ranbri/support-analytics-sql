-- Business question: who are the top 3 associates by CSAT within each
-- team lead's group, with at least 15 tickets so it is not noise?
-- Note: I first wrote this with rank(). CSAT averages repeat a lot in this
-- data, so rank() kept every tie and returned 100 rows. row_number() forces
-- exactly one associate per position, so this returns exactly top 3 per lead,
-- 30 rows for 10 leads.

with associate_stats as (
  select
    a.full_name,
    a.site,
    a.team_lead,
    count(t.ticket_id) as tickets_handled,
    round(avg(t.csat_score), 2) as avg_csat
  from support_analytics.associates a
  join support_analytics.tickets t
    on t.associate_id = a.associate_id
  group by a.full_name, a.site, a.team_lead
  having count(t.ticket_id) >= 15
),
ranked as (
  select
    *,
    row_number() over (
      partition by team_lead
      order by avg_csat desc, tickets_handled desc
    ) as csat_rank
  from associate_stats
)
select *
from ranked
where csat_rank <= 3
order by team_lead, csat_rank;
