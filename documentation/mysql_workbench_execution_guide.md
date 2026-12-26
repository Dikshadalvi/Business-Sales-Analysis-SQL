# Step-by-Step MySQL Workbench Execution Guide

Use this guide to execute the `Business-Sales-Analysis-SQL` project on a live **MySQL 8.0** server (MySQL **8.0.16 or newer** is recommended so all `CHECK` constraints in `02_create_tables.sql` are actively enforced).

---

## 1. Prerequisites

1. **Install MySQL Server 8.0** (Community Edition) and **MySQL Workbench** from the official MySQL installer.
2. Ensure the **MySQL80** Windows service is running (`Services` -> `MySQL80` -> `Running`).
3. Confirm your MySQL user (`root` or a user with `CREATE`, `DROP`, `INSERT`, `SELECT`, and `INDEX` privileges).

---

## 2. Connect to Your Local MySQL 8.0 Server

1. Open **MySQL Workbench**.
2. Under **MySQL Connections**, click your local connection (e.g., `Local instance MySQL80` on `localhost:3306`).
3. Enter your password and verify the **Query 1** tab opens cleanly.
4. *(Optional)* Verify server version and SQL mode by running:
   ```sql
   SELECT VERSION(), @@sql_mode;
   ```
   - Confirm version starts with `8.0.` (ideally `8.0.16+`).
   - Confirm `ONLY_FULL_GROUP_BY` is supported cleanly (all scripts in `sql/` are written to comply with `ONLY_FULL_GROUP_BY`).

---

## 3. Execute the Setup Scripts in Exact Order (`01` -> `03`)

> **Important:** Run each file using **Execute the selected portion or the entire script** (the **lightning bolt** icon without the `I` cursor, or `Ctrl + Shift + Enter`). Do **not** skip or reorder `01`, `02`, or `03`.

### Step 1: Create the Database (`01_create_database.sql`)
1. In MySQL Workbench, choose **File -> Open SQL Script...** (`Ctrl + Shift + O`).
2. Select `sql/01_create_database.sql`.
3. Click the **Execute** lightning bolt (`Ctrl + Shift + Enter`).
4. Check the **Action Output** panel at the bottom: confirm `DROP DATABASE`, `CREATE DATABASE`, and `USE business_sales_db` all show green checkmarks.
5. Click the **Refresh** icon in the **Schemas** sidebar to confirm `business_sales_db` appears.

### Step 2: Create Tables, Constraints, and Indexes (`02_create_tables.sql`)
1. Open `sql/02_create_tables.sql`.
2. Execute the full script (`Ctrl + Shift + Enter`).
3. Confirm the **Action Output** shows green checkmarks for:
   - `DROP TABLE IF EXISTS` (child tables `order_items` and `orders` before `products` and `customers`)
   - `CREATE TABLE` for `customers`, `products`, `orders`, and `order_items`
   - All 8 `CREATE INDEX` statements
4. Refresh the **Schemas** sidebar and expand `business_sales_db -> Tables` to verify all 4 tables, columns, foreign keys, and indexes exist.

### Step 3: Load Sample Data (`03_insert_sample_data.sql`)
1. Open `sql/03_insert_sample_data.sql`.
2. Execute the full script (`Ctrl + Shift + Enter`).
3. Confirm the **Action Output** shows `COMMIT` succeeded and the row counts match:
   - `customers`: **36 rows**
   - `products`: **18 rows**
   - `orders`: **60 rows**
   - `order_items`: **165 rows**

---

## 4. Execute the Analytical Scripts (`04` -> `07`)

> **Tip:** Each analytical script contains multiple `SELECT` queries. Running the full script (`Ctrl + Shift + Enter`) opens one Result Grid tab per query (`Result 1`, `Result 2`, ...). To run a single query, place your cursor inside that query and press **`Ctrl + Enter`** (lightning bolt with the `I` cursor).

1. **Run `sql/04_basic_analysis.sql`:** Verifies table row counts, segments/regions, catalog pricing bounds, Q4 non-cancelled orders, and high-discount non-cancelled line items.
2. **Run `sql/05_aggregate_analysis.sql`:** Generates **Q1** (total revenue), **Q2** (order counts & status shares), **Q7** (monthly trend), **Q8** (AOV), payment method breakdown, and `HAVING` segment counts.
3. **Run `sql/06_joins_analysis.sql`:** Generates **Q3** (top 5 products), **Q4** (category revenue & profit), **Q5** (top 10 customers), **Q6** (regional sales), **Q9** (lowest-sales & zero-sale products via `LEFT JOIN`), and **Q10** (9 customers with zero orders via `LEFT JOIN`).
4. **Run `sql/07_advanced_business_insights.sql`:** Executes MySQL 8.0 CTEs (`WITH`) and window functions (`DENSE_RANK`, `LAG`, `SUM() OVER`) for the Executive KPI summary, cumulative YTD & MoM growth, category leaders, region-by-segment share, customer value tiers, and bottom-5 product audit.

---

## 5. Generate the EER Diagram & Capture Portfolio Screenshots

1. In MySQL Workbench top menu, click **Database -> Reverse Engineer...** (`Ctrl + R`).
2. Select your local MySQL connection -> click **Next** -> select `business_sales_db` -> click **Next** through execution to generate the EER diagram.
3. Arrange the 4 tables (`customers`, `orders`, `order_items`, `products`) neatly so all foreign-key lines are clearly visible.
4. Save screenshots into `screenshots/` as outlined in [screenshots/README.md](../screenshots/README.md).

---

## 6. Alternative: Quick CLI Execution

If you prefer running via `mysql` CLI after installation:

```bash
mysql -u root -p < sql/01_create_database.sql
mysql -u root -p < sql/02_create_tables.sql
mysql -u root -p < sql/03_insert_sample_data.sql
mysql -u root -p < sql/04_basic_analysis.sql
mysql -u root -p < sql/05_aggregate_analysis.sql
mysql -u root -p < sql/06_joins_analysis.sql
mysql -u root -p < sql/07_advanced_business_insights.sql
```
