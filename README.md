# Support Analytics SQL

I spent four years in customer support operations at Wolt, moving from associate to special projects to shift lead to support automation specialist. A lot of my work was dashboards: Looker with AI-assisted SQL, plus Google Sheets and Apps Script. I wanted a small public project where the SQL is hand-written by me, on data shaped like the operation I actually worked in, so I built this and ran every query live in Postgres (Supabase SQL editor).

## The data

Synthetic, generated in `schema.sql` with `generate_series`. It is modeled on a support operation, not copied from any real system:

- 250 associates across two sites (Tel Aviv and Haifa), grouped under 10 team leads
- 5,000 tickets across chat, email, and phone, with category, first-response minutes, and a CSAT score from 1 to 5
- 1,200 transfer requests between associates, with approval and reason

Because the data is generated from formulas, the patterns in the results are illustrative. The point is the queries, not the findings.

## The questions

1. `queries/01-top-associates.sql` - Which associates handle the most tickets, and what is their average CSAT and first-response time? Joins and aggregation. Top result: Associate 111.
2. `queries/02-transfer-abuse-flag.sql` - Which associates request transfers at a suspicious rate, and how often are they denied? CTEs and a conditional count with `filter`. This is the SQL version of a flag I built at Wolt, where associates abusing transfers were marked for shift leads to handle live. Top result: Associate 13.
3. `queries/03-top3-csat-per-lead.sql` - Top 3 associates by CSAT within each team lead's group, minimum 15 tickets. Window functions with `row_number()` partitioned by lead. I first wrote this with `rank()` and got 100 rows because CSAT averages tie a lot in this data. `row_number()` gives exactly 3 per lead, 30 rows.
4. `queries/04-weekly-trend.sql` - Is volume and CSAT improving week by week? `date_trunc` for weekly buckets and `lag()` for the week-over-week change.
5. `queries/05-sla-breach-by-category.sql` - Which categories breach a 60-minute first-response SLA most, and what is the p90 response time? Breach rate with `filter`, plus `percentile_cont` for p90. Breach rate was a real metric I used at Wolt. Worst here: account and refund.
6. `queries/06-lead-scorecard.sql` - Which team leads' groups handle the fewest tickets per associate, with what CSAT and transfer-denial rate? Left joins so leads with no transfers still show up, and `nullif` to avoid dividing by zero. Bottom result: Lead 8.

## How to run

1. Open any Postgres database, or the Supabase SQL editor.
2. Run `schema.sql`. It creates the `support_analytics` schema, the three tables, and the seed data, then prints the row counts (250, 5000, 1200).
3. Run the files in `queries/` in order. Each one starts with the business question it answers.
