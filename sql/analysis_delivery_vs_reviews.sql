
-- ============================================
-- ANALYSIS 05: DELIVERY DELAYS VS REVIEWS
-- ============================================

WITH review_per_order AS (

    -- One average review score per order
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM staging.order_reviews
    WHERE review_score BETWEEN 1 AND 5
    GROUP BY order_id
),

delivery_per_order AS (

    SELECT
        o.order_id,

        o.delivered_customer_date::DATE
            AS actual_delivery_date,

        o.estimated_delivery_date::DATE
            AS estimated_delivery_date,

        (
            o.delivered_customer_date::DATE
            - o.estimated_delivery_date::DATE
        ) AS delivery_delay_days,

        r.average_review_score

    FROM staging.orders o

    LEFT JOIN review_per_order r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'

      AND o.delivered_customer_date IS NOT NULL

      AND o.estimated_delivery_date IS NOT NULL
),

delivery_categories AS (

    SELECT
        order_id,
        delivery_delay_days,
        average_review_score,

        CASE

            WHEN delivery_delay_days <= 0
                THEN 'On Time or Early'

            WHEN delivery_delay_days BETWEEN 1 AND 7
                THEN '1-7 Days Late'

            WHEN delivery_delay_days BETWEEN 8 AND 14
                THEN '8-14 Days Late'

            ELSE '15+ Days Late'

        END AS delivery_category

    FROM delivery_per_order
)

SELECT

    delivery_category,

    COUNT(*) AS total_orders,

    COUNT(average_review_score)
        AS reviewed_orders,

    ROUND(
        AVG(average_review_score),
        2
    ) AS average_review_score,

    ROUND(
        100.0 * COUNT(average_review_score)
        / NULLIF(COUNT(*), 0),
        2
    ) AS review_coverage_percentage,

    ROUND(
        AVG(delivery_delay_days),
        2
    ) AS average_delay_days

FROM delivery_categories

GROUP BY delivery_category

ORDER BY
    CASE delivery_category
        WHEN 'On Time or Early' THEN 1
        WHEN '1-7 Days Late' THEN 2
        WHEN '8-14 Days Late' THEN 3
        WHEN '15+ Days Late' THEN 4
    END;
