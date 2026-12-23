
-- ============================================
-- REUSABLE BUSINESS ANALYTICS VIEWS
-- OLIST E-COMMERCE PROJECT
-- ============================================


-- VIEW 1: MONTHLY REVENUE

CREATE OR REPLACE VIEW staging.vw_monthly_revenue AS

SELECT

    DATE_TRUNC('month', o.purchase_date)::DATE
        AS sales_month,

    ROUND(SUM(p.payment_value)::NUMERIC, 2)
        AS monthly_revenue,

    COUNT(DISTINCT o.order_id)
        AS total_orders

FROM staging.orders o

JOIN staging.order_payments p
    ON o.order_id = p.order_id

WHERE o.order_status = 'delivered'

GROUP BY 1;


-- ============================================
-- VIEW 2: CUSTOMER RFM BASE METRICS
-- ============================================

CREATE OR REPLACE VIEW staging.vw_customer_rfm AS

WITH order_level AS (

    SELECT

        o.order_id,

        c.customer_unique_id,

        o.purchase_date,

        SUM(p.payment_value) AS order_value

    FROM staging.orders o

    JOIN staging.customers c
        ON o.customer_id = c.customer_id

    JOIN staging.order_payments p
        ON o.order_id = p.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        o.order_id,
        c.customer_unique_id,
        o.purchase_date
)

SELECT

    customer_unique_id,

    MAX(purchase_date)::DATE
        AS last_purchase_date,

    COUNT(DISTINCT order_id)
        AS frequency,

    ROUND(SUM(order_value)::NUMERIC, 2)
        AS monetary_value,

    (
        MAX(MAX(purchase_date)) OVER ()::DATE
        - MAX(purchase_date)::DATE
    ) AS recency_days

FROM order_level

GROUP BY customer_unique_id;


-- ============================================
-- VERIFY VIEWS
-- ============================================

SELECT *
FROM staging.vw_monthly_revenue
ORDER BY sales_month;


SELECT *
FROM staging.vw_customer_rfm
LIMIT 20;
