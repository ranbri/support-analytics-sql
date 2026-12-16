-- Synthetic support operations dataset.
-- 250 associates, 5000 tickets, 1200 transfers across two sites and 10 team leads.
-- Run this first, then run the files in queries/ in order.

create schema if not exists support_analytics;

create table support_analytics.associates (
  associate_id int primary key,
  full_name text not null,
  site text not null,
  team_lead text not null,
  hired_on date not null
);

create table support_analytics.tickets (
  ticket_id int primary key,
  associate_id int references support_analytics.associates(associate_id),
  channel text not null,
  category text not null,
  created_at timestamptz not null,
  resolved_at timestamptz,
  first_response_minutes int,
  csat_score int check (csat_score between 1 and 5)
);

create table support_analytics.transfers (
  transfer_id int primary key,
  ticket_id int references support_analytics.tickets(ticket_id),
  from_associate_id int references support_analytics.associates(associate_id),
  to_associate_id int references support_analytics.associates(associate_id),
  requested_at timestamptz not null,
  approved boolean not null,
  reason text not null
);

insert into support_analytics.associates
select
  g,
  'Associate ' || g,
  case when g % 5 in (0,1) then 'Tel Aviv' else 'Haifa' end,
  'Lead ' || ((g % 10) + 1),
  date '2023-01-01' + (g * 7 % 700)
from generate_series(1, 250) as g;

insert into support_analytics.tickets
select
  g,
  1 + (g * 37 % 250),
  (array['chat','email','phone'])[1 + g % 3],
  (array['delivery','refund','account','technical','fraud-review'])[1 + g % 5],
  timestamptz '2026-09-01 08:00+00' + (g * interval '37 minutes'),
  timestamptz '2026-09-01 08:00+00' + (g * interval '37 minutes') + ((g % 240) + 15) * interval '1 minute',
  1 + (g * 13 % 90),
  1 + (g * 7 % 5)
from generate_series(1, 5000) as g;

insert into support_analytics.transfers
select
  g,
  1 + (g * 29 % 5000),
  1 + (g * 37 % 250),
  1 + ((g * 37 + 11) % 250),
  timestamptz '2026-09-01 09:00+00' + (g * interval '53 minutes'),
  g % 4 <> 0,
  (array['language','workload','escalation','shift-end','specialist'])[1 + g % 5]
from generate_series(1, 1200) as g;

select
  (select count(*) from support_analytics.associates) as associates,
  (select count(*) from support_analytics.tickets) as tickets,
  (select count(*) from support_analytics.transfers) as transfers;
