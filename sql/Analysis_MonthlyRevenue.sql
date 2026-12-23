
-- ============================================
-- ANALYSIS 01: MONTHLY REVENUE & MOM GROWTH
-- ============================================

WITH monthly_revenue AS (

    SELECT
        DATE_TRUNC('month', o.purchase_date) AS revenue_month,

        SUM(p.payment_value) AS monthly_revenue

    FROM staging.orders o

    INNER JOIN staging.order_payments p
        ON o.order_id = p.order_id

    WHERE o.order_status = 'delivered'
      AND o.purchase_date IS NOT NULL

    GROUP BY 1
),

revenue_growth AS (

    SELECT
        revenue_month,
        monthly_revenue,

        LAG(monthly_revenue) OVER (
            ORDER BY revenue_month
        ) AS previous_month_revenue

    FROM monthly_revenue
)

SELECT
    TO_CHAR(revenue_month, 'YYYY-MM') AS month,

    ROUND(monthly_revenue, 2) AS revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(
        100.0 * (
            monthly_revenue - previous_month_revenue
        ) / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage

FROM revenue_growth

ORDER BY revenue_month;
