# Business Sales Data Analysis Using SQL

A structured **MySQL 8.0** portfolio project analyzing fictional B2B and B2C retail sales data across four normalized tables (`customers`, `products`, `orders`, and `order_items`) to answer 10 core business questions and surface actionable revenue, customer, and product insights.

---

## Project Objectives

- Design a normalized relational database (`business_sales_db`) enforcing primary keys, foreign keys, `CHECK` constraints, and analytical indexes.
- Populate realistic multi-region, multi-category sales data spanning calendar year 2025 (`36` customers, `18` products, `60` orders, `165` line items).
- Demonstrate foundational through advanced SQL patterns (`SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, `HAVING`, `LIMIT`, `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`, `INNER JOIN`, `LEFT JOIN`, CTEs, and MySQL 8.0 window functions).
- Translate query outputs into clear, decision-ready business insights.

---

## Technology Stack

- **Database:** MySQL 8.0
- **Language:** SQL (DDL, DML, DQL, CTEs, Window Functions)
- **Tools:** VS Code / Antigravity, MySQL Workbench / MySQL CLI, Git & GitHub

---

## Project Structure

```text
Business-Sales-Analysis-SQL/
├── datasets/                        # CSV snapshots matching 03_insert_sample_data.sql
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   └── order_items.csv
├── sql/                             # Numbered SQL scripts (run 01 -> 07 in order)
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_insert_sample_data.sql
│   ├── 04_basic_analysis.sql
│   ├── 05_aggregate_analysis.sql
│   ├── 06_joins_analysis.sql
│   └── 07_advanced_business_insights.sql
├── documentation/
│   ├── business_insights.md             # Findings & recommendations from query outputs
│   ├── data_dictionary.md               # Full table, column, and constraint reference
│   ├── mysql_workbench_execution_guide.md # Step-by-step MySQL Workbench setup & run guide
│   └── testing_checklist.md             # Pre-flight & live MySQL 8.0 verification checklist
├── screenshots/
│   └── README.md                    # Guide for adding MySQL Workbench screenshots
├── .gitignore
└── README.md
```

---

## Database Schema

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : "included in"

    customers {
        INT customer_id PK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email UK
        VARCHAR phone
        VARCHAR city
        VARCHAR state
        VARCHAR region
        DATE signup_date
        VARCHAR customer_segment
    }

    products {
        INT product_id PK
        VARCHAR product_name
        VARCHAR sku UK
        VARCHAR category
        VARCHAR sub_category
        DECIMAL unit_price
        DECIMAL cost_price
        INT stock_quantity
        BOOLEAN is_active
    }

    orders {
        INT order_id PK
        INT customer_id FK
        DATE order_date
        DATE ship_date
        VARCHAR order_status
        VARCHAR payment_method
        DECIMAL shipping_cost
    }

    order_items {
        INT order_item_id PK
        INT order_id FK
        INT product_id FK
        INT quantity
        DECIMAL unit_price
        DECIMAL discount_pct
    }
```

For full column definitions, constraints, and business formulas, see [documentation/data_dictionary.md](documentation/data_dictionary.md).

---

## Setup & Execution Instructions

### Option A: MySQL Command-Line Client (`mysql`)

1. Clone or open the repository folder:
   ```bash
   cd Business-Sales-Analysis-SQL
   ```
2. Run the setup and seed scripts in order (`01` through `03`):
   ```bash
   mysql -u root -p < sql/01_create_database.sql
   mysql -u root -p < sql/02_create_tables.sql
   mysql -u root -p < sql/03_insert_sample_data.sql
   ```
3. Run the analytical scripts (`04` through `07`):
   ```bash
   mysql -u root -p < sql/04_basic_analysis.sql
   mysql -u root -p < sql/05_aggregate_analysis.sql
   mysql -u root -p < sql/06_joins_analysis.sql
   mysql -u root -p < sql/07_advanced_business_insights.sql
   ```

### Option B: MySQL Workbench

1. Connect to your local **MySQL 8.0** server instance.
2. Open and execute `sql/01_create_database.sql` (click the lightning-bolt **Execute** button).
3. Open and execute `sql/02_create_tables.sql`, then refresh the Schemas panel to confirm all 4 tables appear under `business_sales_db`.
4. Open and execute `sql/03_insert_sample_data.sql` to load the `36` customers, `18` products, `60` orders, and `165` order items.
5. Open and run `04_basic_analysis.sql` through `07_advanced_business_insights.sql` query-by-query or as full scripts to inspect each result grid.

For detailed screenshots/EER diagram steps and troubleshooting, see [documentation/mysql_workbench_execution_guide.md](documentation/mysql_workbench_execution_guide.md) and [documentation/testing_checklist.md](documentation/testing_checklist.md).

> **Note on `datasets/*.csv`:** The CSV files in `datasets/` mirror `03_insert_sample_data.sql` row-for-row for portability (e.g., if you prefer importing via MySQL Workbench Table Data Import Wizard or loading into BI tools like Power BI / Tableau).

---

## Business Questions Answered

1. **What is the total revenue?** (`05_aggregate_analysis.sql`, `07_advanced_business_insights.sql`)
2. **How many orders were placed?** (`05_aggregate_analysis.sql`, `07_advanced_business_insights.sql`)
3. **What are the top 5 best-selling products?** (`06_joins_analysis.sql`)
4. **Which product categories generate the most revenue?** (`06_joins_analysis.sql`, `07_advanced_business_insights.sql`)
5. **Who are the top 10 customers?** (`06_joins_analysis.sql`)
6. **Which regions generate the highest sales?** (`06_joins_analysis.sql`, `07_advanced_business_insights.sql`)
7. **What is the monthly revenue trend?** (`05_aggregate_analysis.sql`, `07_advanced_business_insights.sql`)
8. **What is the average order value (AOV)?** (`05_aggregate_analysis.sql`, `07_advanced_business_insights.sql`)
9. **Which products have the lowest sales?** (`06_joins_analysis.sql`, `07_advanced_business_insights.sql`)
10. **Which customers have not placed any orders?** (`06_joins_analysis.sql`)

---

## Example Queries

### Top 5 Best-Selling Products (`INNER JOIN` + `GROUP BY` + `ORDER BY` + `LIMIT`)

```sql
SELECT
    p.product_id,
    p.sku,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o       ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.product_id, p.sku, p.product_name, p.category
ORDER BY net_revenue DESC, units_sold DESC
LIMIT 5;
```

### Customers With No Orders (`LEFT JOIN` Anti-Join)

```sql
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.region,
    c.customer_segment,
    c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.signup_date ASC;
```

---

## Key Highlights

- **Total Net Revenue:** **\$63,775.20** across **57 valid orders** (3 cancelled out of 60 total), generating **\$23,863.20** in gross profit (**37.42%** margin) and an **AOV of \$1,118.86**.
- **Top Category & Product:** **Electronics** leads with **\$30,599.65** (47.98% of revenue), led by **ProBook 15 Business Laptop** (**\$16,546.20**).
- **Top Region & Peak Month:** **East** leads regional sales (**\$18,802.70**), while **November 2025** was the strongest month (**\$9,757.35**, +100.81% MoM).
- **Untapped Opportunity:** **9 customers** (including 5 in East) have placed zero orders, and **Anti-Fatigue Standing Mat** has **0 units sold** despite strong standing desk demand.

Full quantitative findings and recommendations are documented in [documentation/business_insights.md](documentation/business_insights.md).

---

## Validation Status

- **Verified:** Relational schema integrity, foreign keys, `CHECK` constraints, chronological date rules, and all 10 business question outputs were verified programmatically using an in-memory SQLite relational cross-check over the exact dataset.
- **Pending Local Run:** A live MySQL 8.0 server was not present in the authoring environment, so the `.sql` scripts have **not yet been executed against MySQL 8.0** and `screenshots/` does not yet contain Workbench captures.
