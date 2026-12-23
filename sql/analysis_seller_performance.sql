
-- ============================================
-- ANALYSIS 07: SELLER PERFORMANCE SCORECARD
-- ============================================

WITH review_per_order AS (

    -- Step 1: Calculate average review per order
    SELECT
        order_id,
        AVG(review_score) AS average_review_score

    FROM staging.order_reviews

    WHERE review_score BETWEEN 1 AND 5

    GROUP BY order_id
),

seller_order_details AS (

    -- Step 2: Calculate seller-level order metrics
    SELECT

        oi.seller_id,
        o.order_id,

        COUNT(oi.order_item_id) AS items_sold,

        SUM(oi.price) AS product_revenue,

        o.delivered_customer_date::DATE
            AS actual_delivery_date,

        o.estimated_delivery_date::DATE
            AS estimated_delivery_date,

        r.average_review_score

    FROM staging.order_items oi

    INNER JOIN staging.orders o
        ON oi.order_id = o.order_id

    LEFT JOIN review_per_order r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        oi.seller_id,
        o.order_id,
        o.delivered_customer_date,
        o.estimated_delivery_date,
        r.average_review_score
),

seller_performance AS (

    -- Step 3: Aggregate performance by seller
    SELECT

        seller_id,

        COUNT(DISTINCT order_id)
            AS total_orders,

        SUM(items_sold)
            AS total_items_sold,

        ROUND(
            SUM(product_revenue)::NUMERIC,
            2
        ) AS total_product_revenue,

        ROUND(
            AVG(average_review_score)::NUMERIC,
            2
        ) AS average_review_score,

        COUNT(average_review_score)
            AS reviewed_orders,

        COUNT(*) FILTER (
            WHERE actual_delivery_date
                  <= estimated_delivery_date
              AND actual_delivery_date IS NOT NULL
              AND estimated_delivery_date IS NOT NULL
        ) AS on_time_orders,

        COUNT(*) FILTER (
            WHERE actual_delivery_date
                  > estimated_delivery_date
        ) AS late_orders

    FROM seller_order_details

    GROUP BY seller_id

    HAVING COUNT(DISTINCT order_id) >= 20
)

-- Step 4: Final seller scorecard
SELECT

    sp.seller_id,

    s.seller_city,

    s.seller_state,

    sp.total_orders,

    sp.total_items_sold,

    sp.total_product_revenue,

    sp.average_review_score,

    sp.reviewed_orders,

    ROUND(
        100.0 * sp.on_time_orders
        / NULLIF(
            sp.on_time_orders + sp.late_orders,
            0
        ),
        2
    ) AS on_time_delivery_percentage,

    ROUND(
        100.0 * sp.late_orders
        / NULLIF(
            sp.on_time_orders + sp.late_orders,
            0
        ),
        2
    ) AS late_delivery_percentage

FROM seller_performance sp

INNER JOIN staging.sellers s
    ON sp.seller_id = s.seller_id

ORDER BY
    sp.total_product_revenue DESC;
