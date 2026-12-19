# Olist E-commerce Sales Analysis (MySQL)

A SQL project on the public Brazilian e-commerce dataset published by Olist. I loaded 6 CSV files into MySQL, cleaned and typed the data, built a reporting view, and answered 10 business questions with SQL.

**Tools:** MySQL 8, VS Code (Database Client extension)
**Skills shown:** schema design with keys, data cleaning, multi-table joins, views, CTEs, window functions (`LAG`, `ROW_NUMBER`, `SUM() OVER`), `LEFT JOIN ... IS NULL` checks, data-quality auditing

## Data

Source: "Brazilian E-Commerce Public Dataset by Olist" on Kaggle. Orders run from September 2016 to October 2018.

| Table | Rows |
| --- | --- |
| customers | 99,441 |
| orders | 99,441 |
| order_items | 112,650 |
| products | 32,951 |
| order_payments | 103,886 |
| category_translation | 71 |

## How to rerun

1. Create the `olist` database and the `stg_*` staging tables (all text columns).
2. Import each CSV into its staging table.
3. Build the typed tables (`customers`, `orders`, `products`, `order_items`, `order_payments`, `category_translation`) with `INSERT ... SELECT` from staging.
4. Create the `order_data` view (one row per order item, joined to orders, customers, products and English category names).
5. Run the queries in `queries.sql`.

(Replace these with your actual file names, for example `01_staging.sql`, `02_clean_tables.sql`, `03_view.sql`, `04_queries.sql`.)

## Definitions

- **Revenue** = `SUM(price)` on delivered orders only. Freight is reported separately.
- **Order count** = `COUNT(DISTINCT order_id)`, because the view has one row per item.
- **Repeat customer** = a person (`customer_unique_id`) with more than one delivered order.

## Findings

1. **Revenue reached 13.2 million (assumed BRL) from 96,478 delivered orders.** Average order value is 137.04. Freight adds a further 2.2 million.
2. **Revenue grew about 7.5 times in 20 months.** Monthly revenue went from 111,798 in January 2017 to 838,577 in August 2018. The peak was November 2017 at 987,765 (+52.37% on October). After early 2018 it levelled off at roughly 0.83 to 0.98 million a month.
3. **Revenue is concentrated geographically.** São Paulo (SP) brings 38.33% of revenue, and SP, RJ and MG together bring 63.38%.
4. **A few categories lead.** `health_beauty` (1.23 million), `watches_gifts` (1.17 million) and `bed_bath_table` (1.02 million) are the top three. `watches_gifts` has the highest average item price among the top 10 at 199.04.
5. **Customers rarely come back.** Only 3.00% of customers (2,801 of 93,358) placed more than one delivered order.
6. **Delivery is reliable but not fast.** Orders take about 12.5 days from purchase to delivery, and 8.11% arrive after the estimated date. 97.02% of all orders were delivered and only 0.63% were canceled.

## Things to know before trusting the numbers

- `customer_id` is created per order, so counting repeat buyers with it gives 0%. Use `customer_unique_id`.
- 775 orders have no items, so the item-based view misses them. Questions about orders (status mix, cancellation rate) use the `orders` table.
- Months with very few orders (September to December 2016, and September to October 2018) give extreme percentages, such as a 93.75% cancellation rate on 16 orders. Growth analysis starts in January 2017 for this reason.
- 610 products have no category, and 2 categories (13 products) are missing from the translation file. They appear as `unknown` or with the Portuguese name.

## What I would do next

Add payment analysis (payment type and installments), seller performance, and a dashboard in Power BI.