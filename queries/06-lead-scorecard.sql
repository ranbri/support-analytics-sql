-- Business question: which team leads' groups handle the fewest tickets
-- per associate, with what CSAT and transfer-denial rate?
-- This is the lead side of the flagging I built at Wolt: a metric for
-- shift leads not handling enough tickets.
-- Bottom result on this data: Lead 8.

with lead_tickets as (
  select
    a.team_lead,
    count(distinct a.associate_id) as associates,
    count(t.ticket_id) as tickets,
    round(avg(t.csat_score), 2) as avg_csat
  from support_analytics.associates a
  left join support_analytics.tickets t
    on t.associate_id = a.associate_id
  group by a.team_lead
),
lead_transfers as (
  select
    a.team_lead,
    count(tr.transfer_id) as transfers_requested,
    round(
      100.0 * count(*) filter (where tr.approved = false)
      / nullif(count(tr.transfer_id), 0),
      1
    ) as denial_rate_pct
  from support_analytics.associates a
  left join support_analytics.transfers tr
    on tr.from_associate_id = a.associate_id
  group by a.team_lead
)
select
  lt.team_lead,
  lt.associates,
  lt.tickets,
  round(lt.tickets::numeric / lt.associates, 1) as tickets_per_associate,
  lt.avg_csat,
  ltr.transfers_requested,
  ltr.denial_rate_pct
from lead_tickets lt
join lead_transfers ltr
  on ltr.team_lead = lt.team_lead
order by tickets_per_associate asc;
