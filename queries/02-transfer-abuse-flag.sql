-- Business question: which associates request transfers at a suspicious rate,
-- and how often are they denied?
-- This is the SQL version of a flag I built at Wolt: associates abusing
-- transfers or overloading the system were marked for shift leads to handle live.
-- Top result on this data: Associate 13.

with associate_tickets as (
  select
    associate_id,
    count(*) as tickets_handled
  from support_analytics.tickets
  group by associate_id
),
associate_transfers as (
  select
    from_associate_id as associate_id,
    count(*) as transfers_requested,
    count(*) filter (where approved = false) as transfers_denied
  from support_analytics.transfers
  group by from_associate_id
)
select
  a.full_name,
  a.site,
  a.team_lead,
  at.tickets_handled,
  tr.transfers_requested,
  tr.transfers_denied,
  round(100.0 * tr.transfers_requested / at.tickets_handled, 1) as transfer_rate_pct
from support_analytics.associates a
join associate_tickets at
  on at.associate_id = a.associate_id
join associate_transfers tr
  on tr.associate_id = a.associate_id
order by transfer_rate_pct desc
limit 10;
