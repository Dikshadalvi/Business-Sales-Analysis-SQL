# Final Project Testing Checklist

> **Current Status:** Static compatibility review, relational integrity checks, and dataset metric cross-checks are complete. **Live MySQL 8.0 execution has NOT been performed yet** because no MySQL 8.0 server is installed in the current environment. Check off the live-execution items below only after running them on a real MySQL 8.0 server.

---

## Part A: Pre-Flight Audit (Completed Offline)

- [x] **SQL File Inventory:** All 7 scripts (`01` through `07`) exist in `sql/` and include `USE business_sales_db;`.
- [x] **Execution Order:** `01` (DB) -> `02` (DDL + indexes) -> `03` (transactional seed) -> `04`–`07` (read-only analysis).
- [x] **MySQL 8.0 Compatibility:** Uses `utf8mb4_0900_ai_ci`, `InnoDB`, enforced `CHECK` constraints (`8.0.16+`), `DATE_FORMAT`, `CONCAT`, `WITH` CTEs, window functions (`DENSE_RANK`, `LAG`, `SUM() OVER`), and strict `ONLY_FULL_GROUP_BY`-compliant `GROUP BY` clauses.
- [x] **Revenue Rule Consistency:** All revenue and `net_line_total` calculations across `04`, `05`, `06`, and `07` consistently exclude cancelled orders (`order_status <> 'Cancelled'`).
- [x] **Dataset Integrity:** Verified `03_insert_sample_data.sql` matches `datasets/*.csv` (`36` customers, `18` products, `60` orders, `165` order items; all FKs, `CHECK` rules, and `order_date >= signup_date` satisfied).
- [x] **Insights Alignment:** All values and percentages in [business_insights.md](business_insights.md) match exact SQL calculations.

---

## Part B: Live MySQL 8.0 Execution Checklist (Run After Installing MySQL 8.0)

### 1. Environment & DDL/DML Setup
- [ ] Confirm `SELECT VERSION();` returns `8.0.16` or higher.
- [ ] Execute [01_create_database.sql](../sql/01_create_database.sql) with **0 errors**.
- [ ] Execute [02_create_tables.sql](../sql/02_create_tables.sql) with **0 errors**.
- [ ] Confirm all 4 tables, 3 foreign keys (`fk_orders_customer`, `fk_order_items_order`, `fk_order_items_product`), `CHECK` constraints, and 8 custom indexes exist (`SHOW CREATE TABLE ...` or `SHOW INDEX FROM ...`).
- [ ] Execute [03_insert_sample_data.sql](../sql/03_insert_sample_data.sql) with **0 errors** and `COMMIT` succeeded.

### 2. Analytical Scripts Execution
- [ ] Execute [04_basic_analysis.sql](../sql/04_basic_analysis.sql) — confirm row counts return:
  - `customers`: `36` | `products`: `18` | `orders`: `60` | `order_items`: `165`
- [ ] Execute [05_aggregate_analysis.sql](../sql/05_aggregate_analysis.sql) — verify **Q1, Q2, Q7, Q8** outputs match:
  - `gross_product_revenue` = `66289.00`, `total_discount_given` = `2513.80`, `total_net_revenue` = `63775.20`, `total_units_sold` = `277`
  - `total_orders_placed` = `60`, `valid_non_cancelled_orders` = `57`, `cancelled_orders` = `3`
  - `average_order_value` = `1118.86`, `min_order_value` = `70.65`, `max_order_value` = `4055.10`
- [ ] Execute [06_joins_analysis.sql](../sql/06_joins_analysis.sql) — verify **Q3, Q4, Q5, Q6, Q9, Q10** outputs match:
  - Top product (#1): `ProBook 15 Business Laptop` (`14` units, `16546.20` net revenue)
  - Top category (#1): `Electronics` (`30599.65` net revenue, `9982.65` gross profit)
  - Top customer (#1): `Emma Patel` (`6` orders, `7235.05` total net spend)
  - Top region (#1): `East` (`15` orders, `18802.70` net revenue)
  - Lowest-sales product: `Anti-Fatigue Standing Mat` (`0` units sold, `0.00` net revenue)
  - Customers with zero orders: **9 rows** (`customer_id` 10, 14, 15, 22, 27, 33, 34, 35, 36)
- [ ] Execute [07_advanced_business_insights.sql](../sql/07_advanced_business_insights.sql) — verify Executive KPIs (`gross_margin_pct` = `37.42%`, `total_gross_profit` = `23863.20`), 12 monthly rows (`2025-01` to `2025-12`, cumulative `63775.20`), category rank CTE, region-segment matrix, and 36-row customer value tiers.

### 3. Optional Negative Constraint Verification (Run in a Rolled-Back Test)
- [ ] Verify invalid `region` or `order_status` is rejected by `CHECK` constraints (`Error 3819`).
- [ ] Verify inserting an order with a non-existent `customer_id` is rejected by `fk_orders_customer` (`Error 1452`).

### 4. Portfolio Finalization
- [ ] Capture EER diagram and query result screenshots into `screenshots/`.
- [ ] Update the Validation Status note in [README.md](../README.md) and [business_insights.md](business_insights.md) **only after** live MySQL 8.0 tests pass.
- [ ] Stage, commit, and push to GitHub (`git add . && git commit -m "..."`).
