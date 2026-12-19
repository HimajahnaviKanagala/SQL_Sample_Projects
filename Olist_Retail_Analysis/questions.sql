use olist;

CREATE OR REPLACE VIEW order_data AS
SELECT oi.order_id,
       oi.order_item_id,
       o.order_status,
       o.order_purchase_timestamp as purchase_ts,
       o.order_delivered_customer_date AS delivered_ts,
       o.order_estimated_delivery_date AS estimated_ts,
       c.customer_id,
       c.customer_unique_id,
       c.city,
       c.state,
       oi.product_id,
       COALESCE(t.category_name_english, p.category_name, 'unknown') AS category,
       oi.price,
       oi.freight_value,
       oi.price + oi.freight_value AS item_total
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.category_name = t.category_name;

SELECT COUNT(*) FROM order_data;
-- Q1. Headline numbers (delivered only): number of orders, number of items,total revenue, total freight, average order value (revenue / distinct orders).
SELECT COUNT(DISTINCT order_id)               AS total_orders,
       COUNT(*)                               AS total_items,
       SUM(price)                             AS revenue,
       SUM(freight_value)                     AS total_freight,
       SUM(price) / COUNT(DISTINCT order_id)  AS average_order_value
FROM order_data
WHERE order_status = 'delivered';
-- Q2. Revenue and number of orders per month (delivered only), oldest month first.Hint: DATE_FORMAT(purchase_ts, '%Y-%m')
SELECT DATE_FORMAT(purchase_ts, '%Y-%m') as order_month,
COUNT(DISTINCT order_id) as total_orders,
SUM(price) as Revenue
FROM order_data
WHERE order_status = "delivered"
GROUP BY DATE_FORMAT(purchase_ts, '%Y-%m')
ORDER BY order_month ASC;
-- Q3. Top 10 categories by revenue, with number of orders and average item price.
SELECT category,SUM(price) AS Revenue,
COUNT(DISTINCT order_id) AS total_orders,
AVG(price) as avg_item_price
FROM order_data
WHERE order_status = "delivered"
GROUP BY category
ORDER BY Revenue DESC LIMIT 10;
-- Q4. Revenue by state, highest first, with each state's % share of total revenue.
SELECT state, SUM(price) AS Revenue,
ROUND(SUM(price) * 100.0 /SUM(SUM(price)) OVER(), 2) AS revenue_share_pct
FROM order_data
WHERE order_status = "delivered"
GROUP BY state
ORDER BY Revenue DESC;

-- Q5a: status mix
SELECT order_status,
       COUNT(*) AS orders,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Q5b: monthly cancellation rate
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
       COUNT(*) AS total_orders,
       SUM(order_status = 'canceled') AS canceled_orders,
       ROUND(SUM(order_status = 'canceled') * 100.0 / COUNT(*), 2) AS cancellation_rate_pct
FROM orders
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;

-- Q6. Delivery performance (delivered orders with a delivered_ts):
--     average days from purchase to delivery, and % of orders delivered AFTER estimated_ts.
--     Hint: DATEDIFF(delivered_ts, purchase_ts)
SELECT
ROUND(AVG(DATEDIFF(delivered_ts, purchase_ts)), 2) AS avg_days,
ROUND(
    COUNT(DISTINCT CASE WHEN delivered_ts > estimated_ts THEN order_id END) * 100.0
    / COUNT(DISTINCT order_id), 2
) AS pct_delivered_after_estimate
from order_data
WHERE order_status = 'delivered'
AND delivered_ts IS NOT NULL;

-- Q7. Repeat customers: the share of real people (customer_unique_id) who placed
--     more than one distinct order. Why does customer_id give a wrong answer here?
WITH customer_orders AS (
    SELECT
    customer_unique_id,
    COUNT(DISTINCT order_id) AS order_count
    FROM order_data
    WHERE order_status = 'delivered'
    GROUP BY customer_unique_id
)
SELECT
COUNT(*) AS total_customers,
COUNT(CASE WHEN order_count > 1 THEN 1 END) AS repeated_customers,
ROUND(
    COUNT(CASE WHEN order_count > 1 THEN 1 END) * 100.0 / COUNT(*),
    2
) AS repeat_customer_share_pct
FROM customer_orders;
-- Q8. Month-over-month revenue growth % using LAG() over your Q2 result (use a CTE).
WITH MOM AS (
    SELECT 
    DATE_FORMAT(purchase_ts, '%Y-%m') AS order_month,
    COUNT(DISTINCT order_id) as total_orders,
    SUM(price) AS Revenue
    FROM order_data
    WHERE order_status = 'delivered' AND purchase_ts >= '2017-01-01'
    GROUP BY DATE_FORMAT(purchase_ts, '%Y-%m')
),
MOM_With_lag AS (
    SELECT
    order_month,
    total_orders,
    Revenue,
    LAG(Revenue) OVER(ORDER BY order_month ASC) as prev_month_revenue
    FROM MOM
)
SELECT 
order_month,
total_orders,
Revenue,
prev_month_revenue,
ROUND((Revenue - prev_month_revenue) * 100.0 / prev_month_revenue, 2) AS mom_revenue_growth_pct
FROM MOM_With_lag
ORDER BY order_month ASC;

-- Q9. Products that exist in `products` but were never ordered (LEFT JOIN ... IS NULL).
SELECT p.product_id,
p.category_name
FROM products p
LEFT JOIN order_data o
ON p.product_id = o.product_id
WHERE o.product_id IS NULL;

SELECT COUNT(DISTINCT product_id) FROM order_items;

SELECT p.category_name, COUNT(*) AS products
FROM products p
LEFT JOIN category_translation t ON p.category_name = t.category_name
WHERE t.category_name IS NULL
GROUP BY p.category_name
ORDER BY products DESC;

-- Q10. Top 3 categories by revenue inside each state (ROW_NUMBER() or RANK() with PARTITION BY).
WITH state_category_revenue AS(
SELECT state, category,
SUM(price) AS Revenue
from order_data
WHERE order_status = 'delivered'
GROUP BY state, category
),
ranked_categories AS (
    SELECT
    state, category, Revenue,
    ROW_NUMBER() OVER(PARTITION BY state ORDER BY Revenue DESC) AS category_rank
    FROM state_category_revenue
)
SELECT
state,
category,
Revenue,
category_rank
FROM ranked_categories
WHERE category_rank <=3
ORDER BY state ASC, category_rank ASC;
