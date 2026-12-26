-- ============================================================================
-- File:        04_basic_analysis.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Exploratory and foundational SQL queries demonstrating
--              SELECT, WHERE, ORDER BY, LIMIT, COUNT(), MIN(), and MAX().
-- Target DBMS: MySQL 8.0+
-- ============================================================================

USE business_sales_db;

-- ----------------------------------------------------------------------------
-- 1. Preview table row counts across the database
-- ----------------------------------------------------------------------------
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'products' AS table_name, COUNT(*) AS row_count FROM products
UNION ALL
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_items' AS table_name, COUNT(*) AS row_count FROM order_items;

-- ----------------------------------------------------------------------------
-- 2. Inspect customer segments and geographic coverage
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    region,
    customer_segment
FROM customers
ORDER BY region ASC, customer_segment ASC;

-- ----------------------------------------------------------------------------
-- 3. Filter active Electronics products priced above $150 (WHERE + ORDER BY)
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    sku,
    product_name,
    sub_category,
    unit_price,
    cost_price,
    ROUND(unit_price - cost_price, 2) AS unit_gross_margin
FROM products
WHERE category = 'Electronics'
  AND unit_price > 150.00
  AND is_active = TRUE
ORDER BY unit_price DESC;

-- ----------------------------------------------------------------------------
-- 4. Top 5 most expensive products in the catalog (ORDER BY + LIMIT)
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    category,
    unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- 5. Product catalog price range (MIN / MAX / COUNT)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                AS total_products,
    MIN(unit_price)         AS lowest_unit_price,
    MAX(unit_price)         AS highest_unit_price,
    ROUND(AVG(unit_price), 2) AS avg_catalog_price
FROM products;

-- ----------------------------------------------------------------------------
-- 6. Orders date range and status distribution overview
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)        AS total_order_records,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS latest_order_date
FROM orders;

-- ----------------------------------------------------------------------------
-- 7. Filter Q4 2025 non-cancelled orders (WHERE date range + ORDER BY + LIMIT)
-- ----------------------------------------------------------------------------
SELECT
    order_id,
    customer_id,
    order_date,
    ship_date,
    order_status,
    payment_method,
    shipping_cost
FROM orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
  AND order_status <> 'Cancelled'
ORDER BY order_date DESC, order_id DESC
LIMIT 15;

-- ----------------------------------------------------------------------------
-- 8. High-discount non-cancelled line items (discount >= 10%) for pricing review
-- ----------------------------------------------------------------------------
SELECT
    oi.order_item_id,
    oi.order_id,
    o.order_status,
    oi.product_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS net_line_total
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE oi.discount_pct >= 10.00
  AND o.order_status <> 'Cancelled'
ORDER BY net_line_total DESC
LIMIT 10;
