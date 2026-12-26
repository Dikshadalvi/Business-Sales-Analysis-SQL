# Business Insights Report — `business_sales_db`

> **Methodology & Verification Note:**  
> All metrics below are derived directly from the 2025 fictional dataset (`36` customers, `18` products, `60` orders, `165` order items) stored in [03_insert_sample_data.sql](../sql/03_insert_sample_data.sql) and [datasets/](../datasets/).  
> *Net Revenue* excludes the `3` `Cancelled` orders (`order_status <> 'Cancelled'`) and reflects line-item discounts (`discount_pct`).  
> *Execution Transparency:* Because a local MySQL 8.0 server was not installed in the authoring environment, these exact dataset aggregations and constraint checks were verified using an in-memory SQLite relational cross-check rather than a live MySQL 8.0 daemon. Run the scripts in MySQL 8.0 before capturing final query screenshots.

---

## Executive KPI Summary

| Metric | Value | Business Question |
| :--- | :---: | :--- |
| **Gross Product Revenue (Excl. Cancelled)** | **\$66,289.00** | Q1 |
| **Total Discounts Granted** | **\$2,513.80** | Q1 |
| **Total Net Revenue** | **\$63,775.20** | Q1 |
| **Total Gross Profit** | **\$23,863.20** | Advanced |
| **Overall Gross Margin** | **37.42%** | Advanced |
| **Total Orders Placed (All Statuses)** | **60** | Q2 |
| **Valid (Non-Cancelled) Orders** | **57** (95.00%) | Q2 |
| **Total Units Sold (Valid Orders)** | **277** | Q1 / Q8 |
| **Average Order Value (AOV)** | **\$1,118.86** | Q8 |
| **Order Value Range (Min – Max)** | **\$70.65 – \$4,055.10** | Q8 |
| **Active Buying Customers / Registered** | **27 / 36** (75.00%) | Q10 |

---

## Detailed Findings by Business Question

### 1. What is the total revenue?
- **Net Revenue:** **\$63,775.20** across `57` non-cancelled orders (`277` total units sold).
- **Gross Product Revenue:** **\$66,289.00**, with **\$2,513.80** (~3.79% effective discount rate) granted via line-item promotions.
- **Gross Profit:** **\$23,863.20** (**37.42%** gross margin).

### 2. How many orders were placed?
A total of **60 orders** were placed in calendar year 2025:

| Order Status | Order Count | Share of Orders | Shipping Fees |
| :--- | :---: | :---: | :---: |
| `Completed` | 48 | 80.00% | \$609.66 |
| `Shipped` | 8 | 13.33% | \$104.93 |
| `Cancelled` | 3 | 5.00% | \$54.97 |
| `Processing` | 1 | 1.67% | \$9.99 |

- A **5.00% cancellation rate** indicates healthy fulfillment reliability, though auditing the 3 cancelled orders can confirm whether stockouts or payment friction caused drop-offs.

### 3. What are the top 5 best-selling products?
Ranked by **net revenue**, the top 5 products generate **\$46,112.85**—accounting for **72.31%** of total net revenue:

| Rank | SKU | Product Name | Category | Units Sold | Orders | Net Revenue |
| :---: | :--- | :--- | :--- | :---: | :---: | :---: |
| 1 | `SKU-EL-101` | ProBook 15 Business Laptop | Electronics | 14 | 11 | \$16,546.20 |
| 2 | `SKU-OF-202` | Standing Desk Pro 60 | Office Furniture | 23 | 17 | \$13,237.90 |
| 3 | `SKU-OF-201` | ErgoMesh Executive Chair | Office Furniture | 22 | 15 | \$7,206.85 |
| 4 | `SKU-EL-102` | UltraWide 34-Inch Monitor | Electronics | 11 | 9 | \$5,264.45 |
| 5 | `SKU-EL-103` | Wireless ANC Headset | Electronics | 23 | 11 | \$3,857.45 |

- **Insight:** `ProBook 15 Business Laptop` leads revenue (\$16.55K) due to its high ticket price (\$1,199), while `Standing Desk Pro 60` and `Wireless ANC Headset` tie for highest unit volume among the top 5 (23 units each).

### 4. Which product categories generate the most revenue?

| Category | Active SKUs Sold | Orders | Units Sold | Net Revenue | Revenue Share | Gross Profit | Margin % |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Electronics** | 5 | 38 | 84 | \$30,599.65 | 47.98% | \$9,982.65 | 32.62% |
| **Office Furniture** | 4 | 36 | 65 | \$23,125.55 | 36.26% | \$8,257.55 | 35.71% |
| **Accessories** | 4 | 42 | 94 | \$6,713.90 | 10.53% | \$3,482.90 | 51.88% |
| **Software & Supplies** | 4 | 18 | 34 | \$3,336.10 | 5.23% | \$2,140.10 | 64.15% |

- **Insight:** **Electronics** and **Office Furniture** together contribute **84.24%** of total net revenue. However, **Software & Supplies** (64.15% margin) and **Accessories** (51.88% margin) deliver substantially higher percentage margins, making them ideal high-margin attach/bundle items at checkout.

### 5. Who are the top 10 customers?

| Rank | Customer Name | Region | Segment | Orders | Units | Net Spend | Avg Order Value |
| :---: | :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| 1 | Emma Patel | East | Corporate | 6 | 34 | \$7,235.05 | \$1,205.84 |
| 2 | Harper Anderson | East | Corporate | 3 | 15 | \$6,736.05 | \$2,245.35 |
| 3 | Scarlett Lewis | South | Small Business | 4 | 21 | \$5,133.75 | \$1,283.44 |
| 4 | Daniel Thomas | South | Consumer | 1 | 7 | \$4,055.10 | \$4,055.10 |
| 5 | Ethan Brooks | North | Small Business | 3 | 15 | \$3,989.85 | \$1,329.95 |
| 6 | Amelia Wilson | North | Corporate | 3 | 15 | \$3,717.30 | \$1,239.10 |
| 7 | Mason Kim | West | Corporate | 4 | 19 | \$3,315.80 | \$828.95 |
| 8 | Samuel Walker | East | Corporate | 3 | 12 | \$2,862.15 | \$954.05 |
| 9 | Sophia Martinez | West | Consumer | 2 | 16 | \$2,699.10 | \$1,349.55 |
| 10 | Aarav Mehta | North | Corporate | 3 | 13 | \$2,690.65 | \$896.88 |

- **Insight:** Six of the top 10 customers belong to the **Corporate** segment. Overall, **Corporate** accounts generate **\$31,787.35** (49.84% of revenue across 30 orders), followed by **Consumer** (\$17,252.20) and **Small Business** (\$14,735.65). The **4 VIP customers** (`>= $4,000` spend) alone drive **\$23,159.95** (36.31% of total revenue).

### 6. Which regions generate the highest sales?

| Region | Buying Customers | Orders | Units Sold | Net Revenue | Revenue Share | Regional AOV |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **East** | 4 | 15 | 71 | \$18,802.70 | 29.48% | \$1,253.51 |
| **North** | 8 | 16 | 78 | \$17,367.15 | 27.23% | \$1,085.45 |
| **South** | 7 | 12 | 62 | \$16,226.80 | 25.44% | \$1,352.23 |
| **West** | 8 | 14 | 66 | \$11,378.55 | 17.84% | \$812.75 |

- **Insight:** **East** leads total revenue (\$18,802.70) despite having only 4 active buyers—indicating high customer concentration (Emma Patel + Harper Anderson drive \$13,971.10). **South** achieves the highest regional AOV (\$1,352.23), while **West** trails in AOV (\$812.75) despite tying North for the largest active buyer count (8 customers).

### 7. What is the monthly revenue trend?

| Month | Orders | Units Sold | Net Revenue | Cumulative YTD | MoM Growth % |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `2025-01` | 4 | 21 | \$3,490.75 | \$3,490.75 | — |
| `2025-02` | 3 | 17 | \$3,907.15 | \$7,397.90 | +11.93% |
| `2025-03` | 4 | 24 | \$6,541.75 | \$13,939.65 | +67.43% |
| `2025-04` | 4 | 20 | \$5,717.05 | \$19,656.70 | -12.61% |
| `2025-05` | 5 | 24 | \$7,281.75 | \$26,938.45 | +27.37% |
| `2025-06` | 4 | 13 | \$4,441.90 | \$31,380.35 | -39.00% |
| `2025-07` | 4 | 18 | \$2,366.85 | \$33,747.20 | -46.72% |
| `2025-08` | 5 | 23 | \$3,745.65 | \$37,492.85 | +58.25% |
| `2025-09` | 6 | 27 | \$7,420.35 | \$44,913.20 | +98.11% |
| `2025-10` | 5 | 24 | \$4,858.90 | \$49,772.10 | -34.52% |
| `2025-11` | 7 | 39 | \$9,757.35 | \$59,529.45 | +100.81% |
| `2025-12` | 6 | 27 | \$4,245.75 | \$63,775.20 | -56.49% |

- **Insight:** Revenue peaks in **November 2025 (\$9,757.35, +100.81% MoM)** during Q4 procurement/holiday demand, with strong secondary peaks in **September (\$7,420.35)** and **May (\$7,281.75)**. Mid-summer (**July: \$2,366.85**) shows the sharpest seasonal dip.

### 8. What is the average order value?
- **Average Order Value (AOV):** **\$1,118.86** across 57 valid orders (minimum **\$70.65**, maximum **\$4,055.10**).

### 9. Which products have the lowest sales?
Using a `LEFT JOIN` from `products` to `order_items` ensures zero-sale SKUs are surfaced alongside low-velocity SKUs:

| SKU | Product Name | Category | Unit Price | Units Sold | Net Revenue |
| :--- | :--- | :--- | :---: | :---: | :---: |
| `SKU-AC-304` | Anti-Fatigue Standing Mat | Accessories | \$69.00 | 0 | \$0.00 |
| `SKU-SS-404` | Archival Laser Toner Pack | Software & Supplies | \$79.00 | 2 | \$158.00 |
| `SKU-SS-402` | Cloud Backup 2TB Plan (1Y) | Software & Supplies | \$99.00 | 4 | \$391.05 |
| `SKU-OF-204` | Modular 3-Drawer Cabinet | Office Furniture | \$229.00 | 4 | \$824.40 |
| `SKU-EL-105` | Mono Laser Network Printer | Electronics | \$289.00 | 10 | \$2,759.95 |

- **Insight:** `Anti-Fatigue Standing Mat` (`SKU-AC-304`) recorded **0 sales** despite `Standing Desk Pro 60` being the #2 revenue product (23 units sold). This points to an immediate cross-sell gap.

### 10. Which customers have not placed any orders?
A `LEFT JOIN` anti-join (`WHERE o.order_id IS NULL`) identified **9 registered customers** (25.00% of the customer base) with zero orders:

| Customer ID | Name | City, State | Region | Segment | Signup Date |
| :---: | :--- | :--- | :--- | :--- | :---: |
| 15 | James Garcia | Charlotte, NC | South | Small Business | `2024-06-18` |
| 10 | Isabella Rossi | Pittsburgh, PA | East | Consumer | `2024-08-09` |
| 14 | Charlotte Davis | Newark, NJ | East | Consumer | `2024-10-04` |
| 27 | Jack Robinson | Boston, MA | East | Small Business | `2024-12-19` |
| 22 | Abigail White | Boston, MA | East | Consumer | `2025-01-28` |
| 33 | Chloe Hall | Dallas, TX | South | Consumer | `2025-09-14` |
| 34 | Logan Allen | Milwaukee, WI | North | Small Business | `2025-10-03` |
| 35 | Zoe King | Pittsburgh, PA | East | Consumer | `2025-10-27` |
| 36 | Caleb Wright | Seattle, WA | West | Corporate | `2025-11-15` |

- **Insight:** **5 of the 9 non-ordering customers (55.6%) are in the East region**, explaining why East's active buyer count is only 4 despite high total revenue. Targeted re-engagement in East (especially older 2024 signups like IDs 10, 14, 27) can diversify regional revenue and reduce reliance on top VIP accounts.

---

## Actionable Business Recommendations

1. **Bundle Standing Desks with Standing Mats:** Attach `Anti-Fatigue Standing Mat` (\$69, 0 sales) as a discounted add-on whenever a customer adds `Standing Desk Pro 60` (23 units sold) to their cart.
2. **Launch an East Region Activation Campaign:** Re-engage the 5 inactive East-region signups (and Corporate prospect Caleb Wright in West) with a first-order incentive to reduce revenue concentration risk on top accounts.
3. **Boost West Region Order Size:** West has 8 active customers (tied for highest) but the lowest AOV (\$812.75 vs. South's \$1,352.23). Introduce tiered Corporate bundle pricing on laptops, monitors, and software licenses in the West region.
4. **Promote High-Margin Software Attach Rates:** `Software & Supplies` carries a **64.15%** gross margin but represents only **5.23%** of revenue. Offer `Office Productivity Suite (1Y)` or `Cloud Backup 2TB Plan (1Y)` at checkout with laptop purchases.
5. **Smooth Mid-Summer Seasonality:** Run targeted B2B refresh campaigns in June–July to counter the July revenue trough (\$2,366.85).
