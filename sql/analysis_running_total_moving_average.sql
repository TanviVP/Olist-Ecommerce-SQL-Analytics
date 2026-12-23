
-- ============================================
-- ANALYSIS 06: RUNNING TOTAL & MOVING AVERAGE
-- ============================================

WITH monthly_revenue AS (

    -- Step 1: Calculate monthly revenue
    SELECT
        DATE_TRUNC('month', o.purchase_date)::DATE
            AS sales_month,

        SUM(p.payment_value) AS monthly_revenue

    FROM staging.orders o

    INNER JOIN staging.order_payments p
        ON o.order_id = p.order_id

    WHERE o.order_status = 'delivered'
      AND o.purchase_date IS NOT NULL

    GROUP BY 1
),

date_range AS (

    -- Step 2: Identify the first and last sales month
    SELECT
        MIN(sales_month) AS first_month,
        MAX(sales_month) AS last_month
    FROM monthly_revenue
),

calendar AS (

    -- Step 3: Generate every calendar month
    SELECT
        GENERATE_SERIES(
            first_month,
            last_month,
            INTERVAL '1 month'
        )::DATE AS sales_month

    FROM date_range
),

complete_revenue AS (

    -- Step 4: Fill missing months with zero revenue
    SELECT
        c.sales_month,

        COALESCE(
            mr.monthly_revenue,
            0
        ) AS monthly_revenue

    FROM calendar c

    LEFT JOIN monthly_revenue mr
        ON c.sales_month = mr.sales_month
)

-- Step 5: Calculate cumulative and moving revenue
SELECT

    TO_CHAR(sales_month, 'YYYY-MM')
        AS sales_month,

    monthly_revenue,

    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_revenue,

    ROUND(
        AVG(monthly_revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS three_month_moving_average

FROM complete_revenue

ORDER BY sales_month;
