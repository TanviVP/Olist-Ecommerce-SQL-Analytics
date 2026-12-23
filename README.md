# Olist E-Commerce Business Analysis & SQL Optimization

**PostgreSQL | Advanced SQL | Data Quality | Business Analytics | Query Optimization**

## Project Overview

This project analyzes the Brazilian E-Commerce Public Dataset by Olist using PostgreSQL to uncover business insights across sales performance, customer behaviour, product contribution, seller performance and delivery experience.

The analysis covers approximately 99K orders and uses advanced SQL techniques to transform raw e-commerce data into meaningful business findings.

## Business Objectives

- Analyze monthly revenue trends and order performance.
- Identify high-performing products and product categories.
- Segment customers using RFM analysis.
- Evaluate customer retention through cohort analysis.
- Investigate the relationship between delivery delays and customer satisfaction.
- Assess seller-level operational performance.
- Validate data quality and evaluate SQL query performance.

## Dataset Overview

The project uses the Brazilian E-Commerce Public Dataset by Olist.

**Source:** [Kaggle – Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The PostgreSQL staging schema contains:

| Table | Description |
|---|---|
| customers | Customer information |
| orders | Order details and timestamps |
| order_items | Products purchased within orders |
| order_payments | Payment transactions |
| order_reviews | Customer ratings and reviews |
| products | Product attributes |
| sellers | Seller information |
| category_translation | Product category translations |
| geolocation | Postal-code geographical information |

Two reusable analytical views were also developed:
- `vw_monthly_revenue`
- `vw_customer_rfm`

## Tools & Technologies

- **Database:** PostgreSQL
- **SQL Environment:** pgAdmin
- **Analysis:** Advanced SQL, CTEs, joins, subqueries, aggregations
- **Window Functions:** RANK, NTILE, LAG, SUM OVER, AVG OVER
- **Optimization:** EXPLAIN ANALYZE, indexing, pre-aggregation, query-plan analysis
- **Documentation:** Markdown and Mermaid ER diagrams

## SQL Analysis

| No. | Analysis | Key techniques |
|---|---|---|
| 1 | Monthly Revenue Trends | Aggregation, CTE, LAG |
| 2 | Top Products by Category | Ranking, window functions |
| 3 | Customer RFM Segmentation | NTILE, CTE |
| 4 | Customer Cohort Retention | Date calculations, CTE |
| 5 | Delivery Delay vs Review Score | CASE WHEN, aggregation |
| 6 | Running Total & Moving Average | Window functions, GENERATE_SERIES |
| 7 | Seller Performance Scorecard | Multi-table joins, HAVING |
| 8 | Product Pareto Analysis | Cumulative percentages, window functions |

## Key Business Insights

### 1. Product Revenue Concentration
- The top 20% of products (6,444 products) contributed **74.82% of item revenue**.
- 8,352 products (25.92% of analyzed products) were required to reach 80% of item revenue.

### 2. Delivery Performance and Customer Satisfaction

| Delivery category | Orders | Average review |
|---|---:|---:|
| On time / early | 89,936 | 4.29 |
| 1–7 days late | 3,672 | 2.72 |
| 8–14 days late | 1,478 | 1.67 |
| 15+ days late | 1,384 | 1.73 |

Orders with delivery delays were associated with substantially lower customer review scores.

### 3. Seller Performance
Evaluated **804 sellers** with at least 20 orders through an operational performance scorecard.

### 4. Customer Analytics
- Created an RFM analytical view covering **93,357 unique customer records**.
- Analyzed repeat purchasing patterns across customer acquisition cohorts.

## Data Quality Validation

Performed checks covering:

- Missing values in key analytical columns.
- Primary-key uniqueness.
- Foreign-key relationship integrity.
- Invalid payment values and instalment counts.
- Product dimensions and weights.
- Product category translation coverage.
- Order timestamp consistency.
- Customer review score validity.

Identified anomalies were documented and retained rather than silently changed or removed.

## SQL Query Optimization

Evaluated analytical query execution using `EXPLAIN ANALYZE` and buffer statistics.

Optimization experiments included:

- Index creation and planner evaluation.
- Table statistics refresh using `ANALYZE`.
- `work_mem` experimentation.
- Pre-aggregation using CTEs.
- Execution-time comparisons and output-equivalence validation.

The original and pre-aggregated monthly revenue queries returned identical results. The original query was retained because the tested pre-aggregation approach did not demonstrate a repeatable performance advantage.

## Repository Structure

```text
Olist-Ecommerce-SQL-Analytics/
│
├── README.md
│
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_quality_checks.sql
│   ├── 03_analytical_views.sql
│   ├── 04_revenue_analysis.sql
│   ├── 05_product_analysis.sql
│   ├── 06_customer_rfm_analysis.sql
│   ├── 07_cohort_analysis.sql
│   ├── 08_delivery_review_analysis.sql
│   ├── 09_seller_performance.sql
│   ├── 10_pareto_analysis.sql
│   └── 11_query_optimization.sql
│
├── documentation/
│   ├── data_dictionary.md
│   ├── er_diagram.mmd
│   ├── business_insights.md
│   └── query_results.md
│
└── dataset/
    └── data_sources.md
```

*Adjust the SQL filenames to match the actual files in your repository.*

## How to Run the Project

1. Install PostgreSQL and open pgAdmin.
2. Create a database named `olist_ecommerce_analytics`.
3. Import the Olist source CSV files into the appropriate raw tables.
4. Execute the database setup and staging scripts.
5. Run the SQL analysis scripts in sequence.
6. Review the analytical views and documented query results.

Refer to the documentation folder for the data dictionary, ER diagram, business insights and detailed query results.

## Project Limitations

- Monthly revenue uses payment values for delivered orders, while product Pareto analysis uses item prices excluding freight.
- Delivery and review analysis identifies association, not causation.
- Seller review metrics are based on order-level reviews and may not isolate individual seller feedback.
- RFM recency is calculated relative to the dataset's latest purchase date.
- Query execution times varied between benchmark runs.

## Author

**Tanvi Pakhale**  
Engineering Graduate | Data Analytics & Business Intelligence

[LinkedIn](https://linkedin.com/in/tanvi-pakhale-454a6a259/) | [GitHub](https://github.com/TanviVP)