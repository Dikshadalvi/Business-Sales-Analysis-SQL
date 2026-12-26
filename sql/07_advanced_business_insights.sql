-- ============================================================================
-- File:        07_advanced_business_insights.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Executive-level MySQL 8.0 analytics using CTEs, window
--              functions (RANK, DENSE_RANK, LAG, running totals), customer
--              segmentation, profitability analysis, and Q1-Q10 summaries.
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE business_sales_db;

-- ----------------------------------------------------------------------------
-- 1. Executive KPI Summary (Covers Q1, Q2, and Q8 in one consolidated view)
-- ----------------------------------------------------------------------------
WITH order_metrics AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_status,
        SUM(oi.quantity) AS order_units,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS order_net_revenue,
        SUM(oi.quantity * p.cost_price) AS order_cost
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p     ON oi.product_id = p.product_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.order_id, o.customer_id, o.order_status
)
SELECT
    (SELECT COUNT(*) FROM orders)                       AS total_orders_including_cancelled,
    COUNT(*)                                            AS valid_orders_placed,
    COUNT(DISTINCT customer_id)                         AS active_buying_customers,
    SUM(order_units)                                    AS total_units_sold,
    ROUND(SUM(order_net_revenue), 2)                    AS total_net_revenue,
    ROUND(SUM(order_net_revenue - order_cost), 2)       AS total_gross_profit,
    ROUND(
        (SUM(order_net_revenue - order_cost) / SUM(order_net_revenue)) * 100.0,
        2
    )                                                   AS gross_margin_pct,
    ROUND(AVG(order_net_revenue), 2)                    AS average_order_value
FROM order_metrics;

-- ----------------------------------------------------------------------------
-- 2. Monthly Revenue Trend with Running Total & Month-over-Month (MoM) Growth
--    (Answers Q7 using CTE + Window Functions LAG() and SUM() OVER)
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        COUNT(DISTINCT o.order_id)         AS order_count,
        SUM(oi.quantity)                   AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    sales_month,
    order_count,
    units_sold,
    net_revenue,
    ROUND(SUM(net_revenue) OVER (ORDER BY sales_month), 2) AS cumulative_ytd_revenue,
    LAG(net_revenue) OVER (ORDER BY sales_month)           AS prev_month_revenue,
    ROUND(
        (net_revenue - LAG(net_revenue) OVER (ORDER BY sales_month))
        / NULLIF(LAG(net_revenue) OVER (ORDER BY sales_month), 0) * 100.0,
        2
    )                                                      AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month ASC;

-- ----------------------------------------------------------------------------
-- 3. Product Category Revenue Share & Top Product Within Each Category
--    (Answers Q3 & Q4 with revenue contribution % and DENSE_RANK)
-- ----------------------------------------------------------------------------
WITH product_perf AS (
    SELECT
        p.category,
        p.product_id,
        p.product_name,
        SUM(oi.quantity) AS units_sold,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue,
        ROUND(
            SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
            - SUM(oi.quantity * p.cost_price),
            2
        ) AS gross_profit
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o       ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.category, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        category,
        product_id,
        product_name,
        units_sold,
        net_revenue,
        gross_profit,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY net_revenue DESC) AS rank_in_category
    FROM product_perf
)
SELECT
    category,
    product_name,
    units_sold,
    net_revenue,
    gross_profit,
    rank_in_category
FROM ranked_products
WHERE rank_in_category <= 2
ORDER BY category ASC, rank_in_category ASC;

-- ----------------------------------------------------------------------------
-- 4. Customer Segment & Regional Revenue Matrix (Covers Q6 + Segment Insights)
-- ----------------------------------------------------------------------------
SELECT
    c.region,
    c.customer_segment,
    COUNT(DISTINCT c.customer_id)                                             AS active_customers,
    COUNT(DISTINCT o.order_id)                                                AS order_count,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        * 100.0
        / SUM(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))) OVER (),
        2
    )                                                                         AS revenue_share_pct
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.region, c.customer_segment
ORDER BY c.region ASC, net_revenue DESC;

-- ----------------------------------------------------------------------------
-- 5. Customer Value Tiers (RFM-style Frequency & Monetary Segmentation)
--    Includes customers with 0 orders via LEFT JOIN (ties into Q5 & Q10).
-- ----------------------------------------------------------------------------
WITH customer_summary AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.region,
        c.customer_segment,
        COUNT(DISTINCT CASE WHEN o.order_status <> 'Cancelled' THEN o.order_id END) AS valid_orders,
        MAX(CASE WHEN o.order_status <> 'Cancelled' THEN o.order_date END)         AS last_order_date,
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
        ) AS lifetime_net_spend
    FROM customers c
    LEFT JOIN orders o       ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.region, c.customer_segment
)
SELECT
    customer_id,
    customer_name,
    region,
    customer_segment,
    valid_orders,
    last_order_date,
    lifetime_net_spend,
    CASE
        WHEN valid_orders = 0           THEN 'Inactive (No Orders)'
        WHEN lifetime_net_spend >= 4000 THEN 'VIP'
        WHEN lifetime_net_spend >= 1500 THEN 'High Value'
        ELSE 'Standard'
    END AS value_tier
FROM customer_summary
ORDER BY lifetime_net_spend DESC, valid_orders DESC;

-- ----------------------------------------------------------------------------
-- 6. Underperforming & Zero-Sale Products Audit (Covers Q9 with Margin View)
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    p.stock_quantity,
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
GROUP BY p.product_id, p.sku, p.product_name, p.category, p.stock_quantity
ORDER BY units_sold ASC, net_revenue ASC
LIMIT 5;
