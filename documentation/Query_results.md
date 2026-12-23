# Olist E-Commerce SQL Analytics
## Query Results & Key Findings

**Database:** PostgreSQL  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist  
**Analytical scope:** Approximately 99K orders

---

## 1. Monthly Revenue Analysis

**SQL techniques:** JOIN, GROUP BY, DATE_TRUNC, CTE, LAG, window functions.

- Analyzed monthly revenue and order volume across 22 active sales months.
- Calculated month-over-month revenue growth.
- Created `vw_monthly_revenue` for reusable monthly reporting.
- Developed a running revenue total and three-month moving average.

**Output:** Monthly revenue trends, order counts, growth rates and cumulative revenue.

## 2. Product Performance Analysis

**SQL techniques:** Multi-table JOIN, aggregation, RANK and window functions.

- Identified top-performing products within product categories.
- Compared product-level sales contributions.
- Used ranking functions to identify leading products.

**Output:** Product rankings and category-level performance.

## 3. Customer RFM Segmentation

**SQL techniques:** CTE, aggregation, NTILE and window functions.

- Developed customer-level recency, frequency and monetary metrics.
- Created `vw_customer_rfm` containing 93,357 customer records.
- Calculated recency relative to the latest purchase date in the dataset.

**Output:** Customer-level RFM metrics and segmentation scores.

## 4. Customer Cohort Retention

**SQL techniques:** CTE, DATE_TRUNC, date calculations and conditional aggregation.

- Grouped customers by their first delivered-order month.
- Analyzed subsequent purchasing activity across monthly cohorts.
- Produced 219 cohort activity rows.

**Output:** Cohort-based repeat-purchase and retention analysis.

## 5. Delivery Delay vs Customer Reviews

**SQL techniques:** CASE WHEN, date arithmetic, JOIN and conditional aggregation.

| Delivery category | Orders | Average review score |
|---|---:|---:|
| On time / early | 89,936 | 4.29 |
| 1–7 days late | 3,672 | 2.72 |
| 8–14 days late | 1,478 | 1.67 |
| 15+ days late | 1,384 | 1.73 |

**Key finding:** Orders with delivery delays had substantially lower average review scores than on-time or early deliveries.

## 6. Running Total and Moving Average

**SQL techniques:** GENERATE_SERIES, SUM OVER and AVG OVER.

- Generated a continuous monthly calendar covering 23 months.
- Calculated cumulative revenue.
- Calculated a rolling three-month average.
- Included November 2016 as a zero-revenue calendar month.

**Output:** Continuous monthly trend analysis with cumulative and smoothed revenue measures.

## 7. Seller Performance Scorecard

**SQL techniques:** Multi-table JOIN, GROUP BY, HAVING and conditional aggregation.

- Evaluated 804 sellers with at least 20 distinct orders.
- Compared order volume, delivery performance and associated customer review metrics.

**Output:** Seller-level operational performance scorecard.

*Review scores are order-level measures and should not be interpreted as seller-specific feedback.*

## 8. Product Pareto Analysis

**SQL techniques:** CTE, SUM OVER, cumulative percentage and ranking.

| Metric | Result |
|---|---:|
| Products analyzed | 32,216 |
| Top 20% of products | 6,444 |
| Revenue contribution of top 20% | 74.82% |
| Products required to reach 80% revenue | 8,352 |
| Percentage of analyzed products required | 25.92% |

**Key finding:** A relatively small share of products contributed a large proportion of total item revenue.

*Revenue is based on item prices and excludes freight charges.*

---

## 9. Data Quality Validation

### Referential Integrity

Validated the following relationships:

- Orders → Customers
- Order items → Orders
- Order items → Products
- Order items → Sellers
- Payments → Orders
- Reviews → Orders

**Result:** Zero unmatched references in the tested relationships.

### Primary Key Uniqueness

| Table | Records | Unique IDs |
|---|---:|---:|
| Orders | 99,441 | 99,441 |
| Customers | 99,441 | 99,441 |
| Products | 32,951 | 32,951 |
| Sellers | 3,095 | 3,095 |

### Additional Findings

- 610 products had missing category values.
- 13 non-null product categories lacked English translations.
- 9 payment records had zero payment values.
- 2 payment records had invalid zero instalment counts.
- 4 products had zero weight values.
- 1,382 distinct orders had timestamp inconsistencies across the two tested chronological relationships.
- No invalid review scores outside the 1–5 range were identified.

**Data handling:** Identified anomalies were retained and documented rather than silently modified or deleted.

---

## 10. SQL Query Optimization

**Techniques evaluated:**

- EXPLAIN ANALYZE
- Buffer and execution-plan analysis
- Index creation and evaluation
- ANALYZE statistics refresh
- work_mem experimentation
- Pre-aggregation using CTEs

### Benchmark observations

| Query version | Median execution time |
|---|---:|
| Original query | 2,146.544 ms |
| Pre-aggregated query | 2,883.809 ms |

**Result:**

- Original and rewritten queries returned identical monthly revenue and order-count results.
- Indexes were tested, but the planner retained sequential scans for this high-coverage analytical query.
- Increasing work_mem eliminated temporary disk spill in an observed execution, but did not establish a consistent speed improvement.
- The pre-aggregation rewrite did not demonstrate a repeatable performance advantage in the observed benchmark runs.
- The original query was retained for its simpler structure and lower observed median execution time.

*Execution times varied across runs and should not be interpreted as a controlled benchmark or guaranteed performance difference.*

---

## 11. Project Summary

This project applied PostgreSQL to a multi-table e-commerce dataset to investigate revenue trends, customer behaviour, product concentration, seller performance and delivery experience.

The work included advanced SQL analysis, reusable views, data-quality validation, relationship documentation and query execution-plan evaluation.