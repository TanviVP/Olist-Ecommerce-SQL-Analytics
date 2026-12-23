
-- ============================================
-- ANALYSIS 04: CUSTOMER COHORT RETENTION
-- ============================================

WITH customer_orders AS (

    -- Step 1: Get each customer's delivered orders
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC(
            'month',
            o.purchase_date
        )::DATE AS order_month

    FROM staging.orders o

    INNER JOIN staging.customers c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.purchase_date IS NOT NULL
),

first_purchase AS (

    -- Step 2: Identify each customer's first purchase
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month

    FROM customer_orders

    GROUP BY customer_unique_id
),

cohort_activity AS (

    -- Step 3: Connect each customer to their cohort
    SELECT
        fp.cohort_month,
        co.order_month,

        (
            EXTRACT(YEAR FROM co.order_month) * 12
            + EXTRACT(MONTH FROM co.order_month)
        )
        -
        (
            EXTRACT(YEAR FROM fp.cohort_month) * 12
            + EXTRACT(MONTH FROM fp.cohort_month)
        ) AS cohort_index,

        co.customer_unique_id

    FROM customer_orders co

    INNER JOIN first_purchase fp
        ON co.customer_unique_id = fp.customer_unique_id
),

cohort_size AS (

    -- Step 4: Calculate original cohort size
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS total_customers

    FROM first_purchase

    GROUP BY cohort_month
),

retention AS (

    -- Step 5: Calculate active customers per cohort month
    SELECT
        cohort_month,
        cohort_index,

        COUNT(DISTINCT customer_unique_id)
            AS active_customers

    FROM cohort_activity

    GROUP BY
        cohort_month,
        cohort_index
)

-- Step 6: Calculate retention percentage
SELECT
    TO_CHAR(r.cohort_month, 'YYYY-MM')
        AS cohort_month,

    r.cohort_index,

    cs.total_customers,

    r.active_customers,

    ROUND(
        100.0 * r.active_customers
        / NULLIF(cs.total_customers, 0),
        2
    ) AS retention_percentage

FROM retention r

INNER JOIN cohort_size cs
    ON r.cohort_month = cs.cohort_month

ORDER BY
    r.cohort_month,
    r.cohort_index;
