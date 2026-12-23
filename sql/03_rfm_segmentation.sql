
-- ============================================
-- ANALYSIS 03: RFM CUSTOMER SEGMENTATION
-- ============================================

WITH order_payments AS (

    -- Aggregate payments at order level first
    SELECT
        order_id,
        SUM(payment_value) AS order_value
    FROM staging.order_payments
    GROUP BY order_id
),

customer_metrics AS (

    SELECT
        o.customer_id,

        MAX(o.purchase_date)::DATE AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(p.order_value) AS monetary

    FROM staging.orders o

    INNER JOIN order_payments p
        ON o.order_id = p.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY o.customer_id
),

snapshot AS (

    SELECT MAX(purchase_date)::DATE AS snapshot_date
    FROM staging.orders
    WHERE order_status = 'delivered'
),

rfm_values AS (

    SELECT
        cm.customer_id,

        (s.snapshot_date - cm.last_purchase_date)
            AS recency,

        cm.frequency,

        cm.monetary

    FROM customer_metrics cm
    CROSS JOIN snapshot s
),

rfm_scores AS (

    SELECT
        customer_id,
        recency,
        frequency,
        monetary,

        NTILE(5) OVER (
            ORDER BY recency DESC
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score

    FROM rfm_values
),

segmentation AS (

    SELECT *,
        CASE

            WHEN r_score >= 4
             AND f_score >= 4
             AND m_score >= 4
                THEN 'Champions'

            WHEN r_score <= 2
             AND f_score >= 4
                THEN 'Cannot Lose Them'

            WHEN r_score >= 3
             AND f_score >= 4
                THEN 'Loyal Customers'

            WHEN r_score >= 4
             AND f_score >= 2
                THEN 'Potential Loyalists'

            WHEN r_score = 5
             AND f_score = 1
                THEN 'New Customers'

            WHEN r_score <= 2
             AND f_score <= 2
                THEN 'Lost Customers'

            WHEN r_score <= 2
                THEN 'At Risk'

            ELSE 'Needs Attention'

        END AS customer_segment

    FROM rfm_scores
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage,
    ROUND(AVG(monetary), 2) AS average_customer_spend,
    ROUND(AVG(frequency), 2) AS average_orders,
    ROUND(AVG(recency), 1) AS average_recency_days

FROM segmentation

GROUP BY customer_segment

ORDER BY customer_count DESC;
