-- ============================================================================
-- File:        05_aggregate_analysis.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Aggregation queries demonstrating GROUP BY, HAVING, SUM(),
--              AVG(), COUNT(), MIN(), and MAX().
--              Business Rule: Net revenue excludes 'Cancelled' orders and
--              accounts for line-item discount percentages.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE business_sales_db;

-- ----------------------------------------------------------------------------
-- Business Question 1: What is the total revenue?
-- (Includes gross revenue before discounts, total discounts, and net revenue)
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(oi.quantity * oi.unit_price), 2)                                AS gross_product_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price * (oi.discount_pct / 100.0)), 2)    AS total_discount_given,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS total_net_revenue,
    SUM(oi.quantity)                                                          AS total_units_sold
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled';

-- ----------------------------------------------------------------------------
-- Business Question 2: How many orders were placed?
-- (Overall order count plus breakdown by order_status)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                                  AS total_orders_placed,
    SUM(CASE WHEN order_status <> 'Cancelled' THEN 1 ELSE 0 END)              AS valid_non_cancelled_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)               AS cancelled_orders
FROM orders;

SELECT
    order_status,
    COUNT(*)                                     AS order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(SUM(shipping_cost), 2)                 AS total_shipping_fees
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- ----------------------------------------------------------------------------
-- Business Question 8: What is the average order value (AOV)?
-- (Computes order-level totals first, then summarizes AVG, MIN, MAX)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                       AS valid_order_count,
    ROUND(SUM(order_revenue), 2)   AS total_net_revenue,
    ROUND(AVG(order_revenue), 2)   AS average_order_value,
    ROUND(MIN(order_revenue), 2)   AS min_order_value,
    ROUND(MAX(order_revenue), 2)   AS max_order_value
FROM (
    SELECT
        o.order_id,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS order_revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.order_id
) AS order_totals;

-- ----------------------------------------------------------------------------
-- Payment method breakdown (GROUP BY + SUM + AVG + COUNT)
-- ----------------------------------------------------------------------------
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id)                                                AS order_count,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        / COUNT(DISTINCT o.order_id),
        2
    )                                                                         AS avg_order_value
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY o.payment_method
ORDER BY net_revenue DESC;

-- ----------------------------------------------------------------------------
-- Customer counts by region and segment (GROUP BY + HAVING)
-- Shows region/segment combinations with at least 3 registered customers.
-- ----------------------------------------------------------------------------
SELECT
    region,
    customer_segment,
    COUNT(*)         AS customer_count,
    MIN(signup_date) AS earliest_signup,
    MAX(signup_date) AS latest_signup
FROM customers
GROUP BY region, customer_segment
HAVING COUNT(*) >= 3
ORDER BY region ASC, customer_count DESC;

-- ----------------------------------------------------------------------------
-- Business Question 7 (Monthly Trend): Monthly order volume & net revenue
-- ----------------------------------------------------------------------------
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m')                                        AS order_month,
    COUNT(DISTINCT o.order_id)                                                AS total_orders,
    SUM(oi.quantity)                                                          AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS monthly_net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        / COUNT(DISTINCT o.order_id),
        2
    )                                                                         AS monthly_aov
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month ASC;
