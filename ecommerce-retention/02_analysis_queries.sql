-- E-commerce retention and revenue | PostgreSQL
-- Run 01_setup_and_sample_data.sql first.
-- All revenue excludes cancelled/refunded orders and is calculated from item lines.

-- 1) Monthly revenue, order count, AOV, and month-over-month revenue change.
WITH order_revenue AS (
  SELECT o.order_id, date_trunc('month',o.order_date)::date AS month,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM ecommerce_retention.orders o
  JOIN ecommerce_retention.order_items oi USING (order_id)
  WHERE o.status = 'completed'
  GROUP BY o.order_id, date_trunc('month',o.order_date)::date
), monthly AS (
  SELECT month, COUNT(*) AS orders, SUM(revenue) AS revenue, AVG(revenue) AS average_order_value
  FROM order_revenue GROUP BY month
)
SELECT month, orders, ROUND(revenue,2) AS revenue, ROUND(average_order_value,2) AS average_order_value,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month),2) AS revenue_change,
       ROUND(100.0 * (revenue / NULLIF(LAG(revenue) OVER (ORDER BY month),0) - 1),1) AS revenue_mom_pct
FROM monthly ORDER BY month;

-- 2) Product and category performance.
SELECT oi.category, oi.product_name,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price),2) AS revenue,
       COUNT(DISTINCT o.order_id) AS orders
FROM ecommerce_retention.orders o JOIN ecommerce_retention.order_items oi USING(order_id)
WHERE o.status='completed'
GROUP BY oi.category, oi.product_name
ORDER BY revenue DESC, oi.product_name;

-- 3) First and second purchase plus days to second purchase.
WITH ranked_orders AS (
  SELECT o.customer_id, o.order_id, o.order_date,
         ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date,o.order_id) AS purchase_number
  FROM ecommerce_retention.orders o WHERE o.status='completed'
)
SELECT c.customer_id,c.customer_name,
       MAX(order_date) FILTER (WHERE purchase_number=1) AS first_purchase,
       MAX(order_date) FILTER (WHERE purchase_number=2) AS second_purchase,
       MAX(order_date) FILTER (WHERE purchase_number=2)
         - MAX(order_date) FILTER (WHERE purchase_number=1) AS days_to_second_purchase
FROM ranked_orders r JOIN ecommerce_retention.customers c USING(customer_id)
GROUP BY c.customer_id,c.customer_name
ORDER BY days_to_second_purchase NULLS LAST,c.customer_id;

-- 4) Monthly buyer retention: of buyers in a month, fraction also buying in the next
-- calendar month. Latest month is excluded because the following month is not observed.
WITH buyer_month AS (
  SELECT DISTINCT o.customer_id,date_trunc('month',o.order_date)::date AS month
  FROM ecommerce_retention.orders o WHERE o.status='completed'
), cohort AS (
  SELECT month,COUNT(*) AS buyers FROM buyer_month GROUP BY month
), returned AS (
  SELECT b.month,COUNT(*) AS next_month_buyers
  FROM buyer_month b JOIN buyer_month n
    ON n.customer_id=b.customer_id AND n.month=(b.month + INTERVAL '1 month')::date
  GROUP BY b.month
), last_month AS (SELECT MAX(month) AS month FROM buyer_month)
SELECT c.month,c.buyers,COALESCE(r.next_month_buyers,0) AS next_month_buyers,
       ROUND(100.0*COALESCE(r.next_month_buyers,0)/NULLIF(c.buyers,0),1) AS next_month_retention_pct
FROM cohort c LEFT JOIN returned r USING(month) CROSS JOIN last_month lm
WHERE c.month < lm.month ORDER BY c.month;

-- 5) Customers with no completed order in the 90 days ending on the latest observed
-- completed purchase date. This uses the dataset's max date as the analysis date.
WITH as_of AS (
  SELECT MAX(order_date) AS analysis_date FROM ecommerce_retention.orders WHERE status='completed'
), last_purchase AS (
  SELECT c.customer_id,c.customer_name,c.region,MAX(o.order_date) AS last_order_date
  FROM ecommerce_retention.customers c
  LEFT JOIN ecommerce_retention.orders o ON o.customer_id=c.customer_id AND o.status='completed'
  GROUP BY c.customer_id,c.customer_name,c.region
)
SELECT lp.customer_id,lp.customer_name,lp.region,lp.last_order_date,
       a.analysis_date,
       a.analysis_date-lp.last_order_date AS days_since_purchase
FROM last_purchase lp CROSS JOIN as_of a
WHERE lp.last_order_date IS NULL OR lp.last_order_date < a.analysis_date-90
ORDER BY lp.last_order_date NULLS FIRST;

-- 6) Customer-level summary and lifetime value (observed completed-order revenue).
WITH per_order AS (
  SELECT o.order_id,o.customer_id,o.order_date,SUM(oi.quantity*oi.unit_price) AS revenue
  FROM ecommerce_retention.orders o JOIN ecommerce_retention.order_items oi USING(order_id)
  WHERE o.status='completed' GROUP BY o.order_id,o.customer_id,o.order_date
)
SELECT c.customer_id,c.customer_name,COUNT(p.order_id) AS completed_orders,
       ROUND(COALESCE(SUM(p.revenue),0),2) AS observed_lifetime_revenue,
       MIN(p.order_date) AS first_order,MAX(p.order_date) AS last_order
FROM ecommerce_retention.customers c LEFT JOIN per_order p USING(customer_id)
GROUP BY c.customer_id,c.customer_name
ORDER BY observed_lifetime_revenue DESC,c.customer_id;
