-- Business question: which associates handle the most tickets,
-- and what is their average CSAT and first-response time?
-- Top result on this data: Associate 111.

select
  a.full_name,
  a.site,
  a.team_lead,
  count(t.ticket_id) as tickets_handled,
  round(avg(t.csat_score), 2) as avg_csat,
  round(avg(t.first_response_minutes), 2) as avg_first_response_minutes
from support_analytics.associates a
join support_analytics.tickets t
  on t.associate_id = a.associate_id
group by a.full_name, a.site, a.team_lead
order by tickets_handled desc
limit 10;
