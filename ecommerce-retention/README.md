# E-commerce Retention and Revenue (PostgreSQL)

A compact portfolio project for exploring online-store revenue, repeat purchases, product performance, and buyer retention.

## What it demonstrates
- Relational joins across customers, orders, and order items
- Revenue and average order value calculations at order level
- CTEs, conditional aggregation, ROW_NUMBER(), LAG(), and date arithmetic
- A next-calendar-month retention definition and an inactivity view
- Business interpretation with explicit data limitations

## Files
- 01_setup_and_sample_data.sql — creates the ecommerce_retention schema, three tables, and fictional sample rows. Safe to rerun for these fixed IDs because inserts use ON CONFLICT DO NOTHING.
- 02_analysis_queries.sql — six analysis queries; run after setup.

## Run it
In pgAdmin, connect to your PostgreSQL server, open Query Tool, paste/run the setup file, then open and run the analysis file. Or from a terminal with psql:

    psql -U YOUR_USER -d YOUR_DATABASE -f 01_setup_and_sample_data.sql
    psql -U YOUR_USER -d YOUR_DATABASE -f 02_analysis_queries.sql

The project schema is isolated as ecommerce_retention. The setup script does not drop existing objects.

## Metric definitions
- Revenue: sum of quantity * unit_price on completed orders only. Cancelled and refunded orders are excluded.
- Average order value (AOV): completed-order revenue divided by completed order count, calculated as the average of per-order totals.
- Month-over-month growth: (current month revenue / prior month revenue) - 1. The first month has no prior month and returns NULL.
- Next-month buyer retention: distinct buyers in a calendar month who also placed a completed order in the immediately following calendar month, divided by buyers in the starting month. Latest observed month is omitted because the following month is not present.
- Days to second purchase: calendar-day difference between a customer's first and second completed orders.
- Inactive customer: no completed order in the 90 days ending on the latest completed order date in this sample. For real reporting, replace the sample's max date with an agreed reporting date and account for data freshness.
- Observed lifetime revenue: revenue in the sample period, not a prediction of future customer value.

## Data and limitations
The dataset is fictional, intentionally small, and covers four months. Its results illustrate the analysis logic rather than real-world commerce behavior. The inactivity metric uses the latest completed order date in the sample as its reference date. Discounts, taxes, shipping, detailed returns, and currency conversion are not modeled.
