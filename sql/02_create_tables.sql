-- ============================================================================
-- File:        02_create_tables.sql
-- Project:     Business Sales Data Analysis Using SQL
-- Description: Defines the four normalized relational tables (customers,
--              products, orders, order_items) with primary keys, foreign keys,
--              check constraints, defaults, and analytical indexes.
-- Target DBMS: MySQL 8.0+ (uses CHECK constraints enforced in MySQL 8.0.16+)
-- ============================================================================

USE business_sales_db;

-- Drop child tables before parent tables to respect foreign key dependencies
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ----------------------------------------------------------------------------
-- 1. Customers Table
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id      INT          NOT NULL AUTO_INCREMENT,
    first_name       VARCHAR(50)  NOT NULL,
    last_name        VARCHAR(50)  NOT NULL,
    email            VARCHAR(120) NOT NULL,
    phone            VARCHAR(25)  NULL,
    city             VARCHAR(60)  NOT NULL,
    state            VARCHAR(60)  NOT NULL,
    region           VARCHAR(20)  NOT NULL,
    signup_date      DATE         NOT NULL,
    customer_segment VARCHAR(30)  NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id),
    CONSTRAINT uq_customers_email UNIQUE (email),
    CONSTRAINT chk_customers_region
        CHECK (region IN ('North', 'South', 'East', 'West')),
    CONSTRAINT chk_customers_segment
        CHECK (customer_segment IN ('Consumer', 'Corporate', 'Small Business'))
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Products Table
-- ----------------------------------------------------------------------------
CREATE TABLE products (
    product_id     INT            NOT NULL AUTO_INCREMENT,
    product_name   VARCHAR(120)   NOT NULL,
    sku            VARCHAR(30)    NOT NULL,
    category       VARCHAR(50)    NOT NULL,
    sub_category   VARCHAR(50)    NOT NULL,
    unit_price     DECIMAL(10, 2) NOT NULL,
    cost_price     DECIMAL(10, 2) NOT NULL,
    stock_quantity INT            NOT NULL DEFAULT 0,
    is_active      BOOLEAN        NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_products PRIMARY KEY (product_id),
    CONSTRAINT uq_products_sku UNIQUE (sku),
    CONSTRAINT chk_products_unit_price CHECK (unit_price > 0),
    CONSTRAINT chk_products_cost_price CHECK (cost_price >= 0),
    CONSTRAINT chk_products_stock_qty  CHECK (stock_quantity >= 0)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Orders Table
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id       INT           NOT NULL AUTO_INCREMENT,
    customer_id    INT           NOT NULL,
    order_date     DATE          NOT NULL,
    ship_date      DATE          NULL,
    order_status   VARCHAR(20)   NOT NULL,
    payment_method VARCHAR(30)   NOT NULL,
    shipping_cost  DECIMAL(8, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_orders_status
        CHECK (order_status IN ('Completed', 'Shipped', 'Processing', 'Cancelled')),
    CONSTRAINT chk_orders_payment
        CHECK (payment_method IN ('Credit Card', 'Debit Card', 'Bank Transfer', 'Digital Wallet')),
    CONSTRAINT chk_orders_shipping_cost
        CHECK (shipping_cost >= 0),
    CONSTRAINT chk_orders_ship_date
        CHECK (ship_date IS NULL OR ship_date >= order_date)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Order Items Table
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id INT            NOT NULL AUTO_INCREMENT,
    order_id      INT            NOT NULL,
    product_id    INT            NOT NULL,
    quantity      INT            NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,
    discount_pct  DECIMAL(5, 2)  NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uq_order_items_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_order_items_quantity   CHECK (quantity > 0),
    CONSTRAINT chk_order_items_unit_price CHECK (unit_price > 0),
    CONSTRAINT chk_order_items_discount   CHECK (discount_pct >= 0 AND discount_pct <= 100)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- Performance Indexes for Analytical Queries
-- ----------------------------------------------------------------------------
CREATE INDEX idx_customers_region    ON customers (region);
CREATE INDEX idx_customers_segment   ON customers (customer_segment);
CREATE INDEX idx_products_category   ON products (category);
CREATE INDEX idx_orders_customer_id  ON orders (customer_id);
CREATE INDEX idx_orders_order_date   ON orders (order_date);
CREATE INDEX idx_orders_status       ON orders (order_status);
CREATE INDEX idx_order_items_order   ON order_items (order_id);
CREATE INDEX idx_order_items_product ON order_items (product_id);
