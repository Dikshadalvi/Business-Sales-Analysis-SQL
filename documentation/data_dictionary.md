# Data Dictionary — `business_sales_db`

This document describes every table, column, data type, key relationship, and constraint in the `business_sales_db` MySQL 8.0 schema defined in [02_create_tables.sql](../sql/02_create_tables.sql).

---

## Schema Relationship Summary

- **One Customer -> Many Orders** (`customers.customer_id` -> `orders.customer_id`)
- **One Order -> Many Order Items** (`orders.order_id` -> `order_items.order_id`)
- **One Product -> Many Order Items** (`products.product_id` -> `order_items.product_id`)
- **Unique Composite Guard:** `(order_id, product_id)` in `order_items` prevents duplicate rows for the same SKU inside a single order (quantities are combined into `quantity`).

---

## 1. `customers`

Stores registered B2C and B2B customer accounts, regional assignments, and account segments. Contains **36 rows** in the sample dataset (including 9 customers with zero placed orders to support inactive-customer analysis).

| Column | Data Type | Nullable | Constraints / Keys | Description |
| :--- | :--- | :--- | :--- | :--- |
| `customer_id` | `INT` | No | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique surrogate identifier for each customer. |
| `first_name` | `VARCHAR(50)` | No | — | Customer's first name. |
| `last_name` | `VARCHAR(50)` | No | — | Customer's last name. |
| `email` | `VARCHAR(120)` | No | `UNIQUE` | Unique contact email address. |
| `phone` | `VARCHAR(25)` | Yes | — | Optional synthetic phone number. |
| `city` | `VARCHAR(60)` | No | — | Customer's city. |
| `state` | `VARCHAR(60)` | No | — | Two-letter US state abbreviation. |
| `region` | `VARCHAR(20)` | No | `CHECK (region IN ('North', 'South', 'East', 'West'))`, `INDEX` | Sales region used for geographic reporting. |
| `signup_date` | `DATE` | No | — | Date the customer registered their account. |
| `customer_segment` | `VARCHAR(30)` | No | `CHECK (customer_segment IN ('Consumer', 'Corporate', 'Small Business'))`, `INDEX` | Account classification for B2C vs. B2B segmentation. |

---

## 2. `products`

Stores the product catalog, pricing, unit cost (for gross profit calculation), and inventory levels. Contains **18 rows** across 4 categories.

| Column | Data Type | Nullable | Constraints / Keys | Description |
| :--- | :--- | :--- | :--- | :--- |
| `product_id` | `INT` | No | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique surrogate identifier for each product. |
| `product_name` | `VARCHAR(120)` | No | — | Display name of the product. |
| `sku` | `VARCHAR(30)` | No | `UNIQUE` | Unique Stock Keeping Unit code (e.g., `SKU-EL-101`). |
| `category` | `VARCHAR(50)` | No | `INDEX` | Top-level product category (`Electronics`, `Office Furniture`, `Accessories`, `Software & Supplies`). |
| `sub_category` | `VARCHAR(50)` | No | — | Granular product sub-category (e.g., `Laptops`, `Seating`). |
| `unit_price` | `DECIMAL(10, 2)` | No | `CHECK (unit_price > 0)` | Current list selling price per unit in USD. |
| `cost_price` | `DECIMAL(10, 2)` | No | `CHECK (cost_price >= 0)` | Internal unit procurement/COGS cost in USD. |
| `stock_quantity` | `INT` | No | `DEFAULT 0`, `CHECK (stock_quantity >= 0)` | Available units on hand. |
| `is_active` | `BOOLEAN` | No | `DEFAULT TRUE` | Indicates whether the SKU is actively sold. |

---

## 3. `orders`

Stores order headers, fulfillment status, payment method, and order dates across calendar year 2025. Contains **60 rows**.

| Column | Data Type | Nullable | Constraints / Keys | Description |
| :--- | :--- | :--- | :--- | :--- |
| `order_id` | `INT` | No | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique surrogate identifier for each order. |
| `customer_id` | `INT` | No | `FOREIGN KEY -> customers(customer_id)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`), `INDEX` | Customer who placed the order. |
| `order_date` | `DATE` | No | `INDEX` | Date the order was placed (`>= customer.signup_date`). |
| `ship_date` | `DATE` | Yes | `CHECK (ship_date IS NULL OR ship_date >= order_date)` | Date shipped (`NULL` for `Processing` or `Cancelled` orders). |
| `order_status` | `VARCHAR(20)` | No | `CHECK (order_status IN ('Completed', 'Shipped', 'Processing', 'Cancelled'))`, `INDEX` | Fulfillment status; `Cancelled` orders are excluded from net revenue KPIs. |
| `payment_method` | `VARCHAR(30)` | No | `CHECK (payment_method IN ('Credit Card', 'Debit Card', 'Bank Transfer', 'Digital Wallet'))` | Payment channel used at checkout. |
| `shipping_cost` | `DECIMAL(8, 2)` | No | `DEFAULT 0.00`, `CHECK (shipping_cost >= 0)` | Shipping fee charged on the order header in USD. |

---

## 4. `order_items`

Line-item bridge table connecting `orders` and `products`, capturing quantity, snapshot unit price, and discount percentage. Contains **165 rows** (2 to 4 items per order; average 2.75 items per order).

| Column | Data Type | Nullable | Constraints / Keys | Description |
| :--- | :--- | :--- | :--- | :--- |
| `order_item_id` | `INT` | No | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique surrogate identifier for each order line item. |
| `order_id` | `INT` | No | `FOREIGN KEY -> orders(order_id)` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`), `INDEX` | Parent order identifier. |
| `product_id` | `INT` | No | `FOREIGN KEY -> products(product_id)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`), `INDEX` | Purchased product identifier. |
| `quantity` | `INT` | No | `CHECK (quantity > 0)` | Number of units ordered on this line. |
| `unit_price` | `DECIMAL(10, 2)` | No | `CHECK (unit_price > 0)` | Unit price snapshot at time of purchase in USD. |
| `discount_pct` | `DECIMAL(5, 2)` | No | `DEFAULT 0.00`, `CHECK (discount_pct >= 0 AND discount_pct <= 100)` | Line-item percentage discount (`0.00` to `15.00` in sample data). |

---

## Key Business Metric Formulas

- **Gross Product Revenue:** `SUM(oi.quantity * oi.unit_price)` (for `o.order_status <> 'Cancelled'`)
- **Net Revenue:** `SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))` (for `o.order_status <> 'Cancelled'`)
- **Gross Profit:** `Net Revenue - SUM(oi.quantity * p.cost_price)`
- **Gross Margin %:** `(Gross Profit / Net Revenue) * 100`
- **Average Order Value (AOV):** `Total Net Revenue / COUNT(DISTINCT valid_orders)`
