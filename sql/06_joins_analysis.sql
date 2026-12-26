-- ============================================================================
-- File:        06_joins_analysis.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Multi-table relational queries demonstrating INNER JOIN and
--              LEFT JOIN across customers, orders, order_items, and products.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE business_sales_db;

-- ----------------------------------------------------------------------------
-- Business Question 3: What are the top 5 best-selling products?
-- Ranked by net revenue (and shows units sold + order appearances).
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    SUM(oi.quantity)                                                          AS units_sold,
    COUNT(DISTINCT o.order_id)                                                AS orders_containing_product,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o       ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id, p.sku, p.product_name, p.category
ORDER BY net_revenue DESC, units_sold DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Business Question 4: Which product categories generate the most revenue?
-- ----------------------------------------------------------------------------
SELECT
    p.category,
    COUNT(DISTINCT p.product_id)                                              AS active_skus_sold,
    COUNT(DISTINCT o.order_id)                                                AS orders_count,
    SUM(oi.quantity)                                                          AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        - SUM(oi.quantity * p.cost_price),
        2
    )                                                                         AS gross_profit
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o       ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY net_revenue DESC;

-- ----------------------------------------------------------------------------
-- Business Question 5: Who are the top 10 customers?
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)                                    AS customer_name,
    c.region,
    c.customer_segment,
    COUNT(DISTINCT o.order_id)                                                AS total_orders,
    SUM(oi.quantity)                                                          AS total_units_purchased,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS total_net_spend,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        / COUNT(DISTINCT o.order_id),
        2
    )                                                                         AS avg_order_value
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.region, c.customer_segment
ORDER BY total_net_spend DESC, total_orders DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- Business Question 6: Which regions generate the highest sales?
-- ----------------------------------------------------------------------------
SELECT
    c.region,
    COUNT(DISTINCT c.customer_id)                                             AS ordering_customers,
    COUNT(DISTINCT o.order_id)                                                AS total_orders,
    SUM(oi.quantity)                                                          AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        / COUNT(DISTINCT o.order_id),
        2
    )                                                                         AS regional_aov
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.region
ORDER BY net_revenue DESC;

-- ----------------------------------------------------------------------------
-- Business Question 9: Which products have the lowest sales?
-- Uses LEFT JOIN so products with ZERO non-cancelled sales also appear!
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    p.unit_price,
    COALESCE(SUM(CASE WHEN o.order_status <> 'Cancelled' THEN oi.quantity ELSE 0 END), 0) AS units_sold,
    ROUND(
        COALESCE(
            SUM(
                CASE
                    WHEN o.order_status <> 'Cancelled'
                    THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS net_revenue
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o       ON oi.order_id = o.order_id
GROUP BY p.product_id, p.sku, p.product_name, p.category, p.unit_price
HAVING units_sold <= 5
ORDER BY units_sold ASC, net_revenue ASC;

-- ----------------------------------------------------------------------------
-- Business Question 10: Which customers have not placed any orders?
-- Uses LEFT JOIN + IS NULL anti-join pattern.
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.city,
    c.state,
    c.region,
    c.customer_segment,
    c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.signup_date ASC, c.customer_id ASC;
