# E-commerce Sales & Customer Analysis | MySQL

**Aman Yadav — Data Analytics portfolio project**

An end-to-end SQL case study using real, anonymized Brazilian e-commerce transactions from Olist (2016–2018). The analysis explores merchandise sales, customer purchasing behavior, regional performance and delivery reliability, then translates the results into actionable business recommendations.

## Project overview

- **Tools:** MySQL 8.0 and MySQL Workbench
- **Dataset:** 99,441 orders; 448,440 records across six relational tables
- **Work completed:** database setup, data import, exploratory analysis, data quality checks, a cleaned product view, and 18 business questions
- **SQL techniques:** joins, aggregation, conditional logic, date functions, CTEs, window functions, ranking, running totals and null handling

## Key results

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Delivered merchandise GMV | BRL 13,221,498.11 |
| Average merchandise order value | BRL 137.04 |
| Cancellation rate | 0.63% |
| Unique delivered-order customers | 93,358 |
| Repeat customer rate (observed period) | 3.00% |
| On-time deliveries (valid date records) | 93.23% |

### Selected business findings

- **Geography:** Sao Paulo accounted for 38.33% of delivered GMV; the top three states accounted for 63.38%.
- **Product categories:** Health and beauty, watches and gifts, and bed, bath and table together generated 25.89% of delivered GMV.
- **Customer value:** High-value customers represented 3.89% of delivered-order customers and 25.53% of delivered GMV.
- **Retention:** Repeat customers averaged 81.20 days between their first and second delivered purchases. This is an observed repeat rate, not a lifetime churn measure.
- **Logistics:** Rio de Janeiro had an 87.89% on-time delivery rate; the volume of late deliveries in Rio de Janeiro and Sao Paulo suggests prioritizing investigation in those states.

Read the [complete findings, recommendations and limitations](documentation/business_insights.md).

## Database relationships

```text
customers.customer_id ── orders.customer_id
orders.order_id       ── order_items.order_id
orders.order_id       ── payments.order_id
order_items.product_id ── products.product_id
products.product_category_name ── category_translation.product_category_name
```

Orders have one or more item/payment records where available. Item and payment data are not joined together for merchandise GMV, avoiding multiplication of rows across those two fact tables. A stable customer identity is represented by `customer_unique_id`, while `customer_id` links the customer record to its order.

| Table | Expected data rows |
|---|---:|
| customers | 99,441 |
| orders | 99,441 |
| order_items | 112,650 |
| products | 32,951 |
| payments | 103,886 |
| category_translation | 71 |

## Repository structure

| File | Purpose |
|---|---|
| [01_database_setup.sql](sql/01_database_setup.sql) | Schema creation and bulk CSV imports |
| [02_data_exploration.sql](sql/02_data_exploration.sql) | Initial counts, order statuses and date range |
| [03_data_cleaning.sql](sql/03_data_cleaning.sql) | Data quality checks and analysis-ready product view |
| [04_business_analysis.sql](sql/04_business_analysis.sql) | 18 business questions, from KPIs to advanced analytics |
| [business_insights.md](documentation/business_insights.md) | Evidence-based insights, recommendations and scope limitations |

## Reproduce the project

1. Download the [original Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle and extract these six CSV files:
   - `olist_customers_dataset.csv`
   - `olist_orders_dataset.csv`
   - `olist_order_items_dataset.csv`
   - `olist_products_dataset.csv`
   - `olist_order_payments_dataset.csv`
   - `product_category_name_translation.csv`
2. Open MySQL Workbench connected to MySQL Server 8.0. Check the server's allowed import directory using `show variables like 'secure_file_priv';`. Copy the six CSV files into that directory. The setup script uses an example Windows MySQL 8.0 Uploads directory; replace the file paths with your server's allowed directory if different. A user with the appropriate permission to run server-side `load data infile` is required.
3. Run the scripts in order (01, 02, 03, 04). The setup script is for a fresh `ecommerce_portfolio` schema; do not run it again against populated tables. Compare imported row counts with the table above.
4. Review the resulting clean product view, query outputs and documented business insights.

No raw CSV files are redistributed in this repository. Download the original files from the credited provider and follow its dataset terms.

## Metric definitions and caveats

- GMV is delivered merchandise value (item prices), not marketplace net revenue or profit; freight is excluded.
- Average order value uses distinct delivered orders with item records. Cancellation rate uses all orders.
- Repeat customers are identified by the stable customer identifier and only within the observed data.
- On-time delivery uses calendar dates and excludes orders with missing actual or estimated dates.
- Q13 and Q14 use purchase months in 2017 to avoid sparse boundary periods. Segmentation thresholds are project-specific choices.

The SQL was developed through hands-on MySQL Workbench practice, with AI-assisted troubleshooting and code review. Business figures were recorded from executed query results; publication copies have minor reproducibility and consistency fixes.

