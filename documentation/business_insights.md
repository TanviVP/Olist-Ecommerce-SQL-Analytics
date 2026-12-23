# Olist E-Commerce Business Analysis
## Business Insights & Recommendations

### 1. Product Revenue Concentration — Pareto Analysis

**Finding:**
- The top 20% of products (6,444 products) generated 74.82% of total item revenue.
- 8,352 products (25.92% of the analyzed product base) were required to generate 80% of item revenue.

**Business implication:**
Revenue is concentrated among a relatively small proportion of products.

**Recommendation:**
Prioritize inventory availability, pricing reviews and promotional planning for high-revenue products while evaluating the performance of the long-tail catalogue.

### 2. Delivery Performance and Customer Satisfaction

**Finding:**

| Delivery category | Orders | Average review score |
|---|---:|---:|
| On time / early | 89,936 | 4.29 |
| 1–7 days late | 3,672 | 2.72 |
| 8–14 days late | 1,478 | 1.67 |
| 15+ days late | 1,384 | 1.73 |

**Business implication:**
Orders with longer delivery delays were associated with substantially lower customer review scores.

**Recommendation:**
Monitor late deliveries, identify recurring logistics bottlenecks and prioritize intervention for orders at risk of significant delays.

*Note: This analysis indicates an association, not proof that delivery delays directly caused lower review scores.*

### 3. Seller Performance Analysis

**Finding:**
- Evaluated 804 sellers with at least 20 orders.
- Compared seller-level order volume, delivery performance and associated customer review metrics.

**Business implication:**
Seller performance varies across operational and customer-experience measures.

**Recommendation:**
Use a consistent seller scorecard to identify high-performing sellers, monitor delivery issues and support sellers requiring operational improvements.

*Note: Reviews are associated with orders and may be attributed to multiple sellers when an order contains items from multiple sellers. They are not necessarily seller-specific feedback.*

### 4. Customer RFM Segmentation

**Finding:**
Customer-level RFM analysis was developed using recency, frequency and monetary value. The analytical view contains 93,357 unique customer records.

**Business implication:**
Customers can be differentiated by purchase activity and monetary contribution rather than treated as a single group.

**Recommendation:**
Develop targeted retention campaigns for valuable and previously active customers, and use re-engagement campaigns for customers with higher recency.

### 5. Customer Cohort Retention

**Finding:**
Analyzed repeat purchasing behaviour across customer acquisition cohorts using delivered orders and monthly cohort activity.

**Business implication:**
Cohort analysis helps assess whether customers acquired in different periods demonstrate different repeat-purchase patterns.

**Recommendation:**
Compare retention across acquisition cohorts and evaluate campaigns or customer experiences that may improve repeat purchasing.

### 6. Monthly Revenue Trends

**Finding:**
Analyzed monthly revenue and order volume across 22 active sales months using an analytical SQL view.

**Business implication:**
Monthly trends help identify changes in sales activity and distinguish revenue movement from changes in order volume.

**Recommendation:**
Use monthly performance monitoring to support sales planning, demand forecasting and commercial decision-making.

### 7. Overall Business Recommendations

1. Prioritize high-contribution products using Pareto analysis.
2. Improve delivery monitoring to reduce late-order exposure.
3. Track seller performance through standardized operational KPIs.
4. Use RFM segments to design differentiated customer retention campaigns.
5. Monitor cohort retention to evaluate repeat-purchase behaviour.
6. Review monthly revenue and order trends for business planning.

---

## Analytical Limitations

- Product revenue is based on item prices and excludes freight charges.
- Monthly revenue is based on payment values for delivered orders; it is a different measure from product item revenue.
- Customer recency is calculated relative to the latest purchase date in the dataset, not the current date.
- Delivery and review analysis establishes association, not causation.
- Seller reviews are order-level measures and may not represent individual seller performance accurately.
- Cohort results show observed activity; months with no activity are not automatically represented as zero-retention observations.