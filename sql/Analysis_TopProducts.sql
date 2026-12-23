
-- ============================================
-- ANALYSIS 02: TOP 10 PRODUCTS PER CATEGORY
-- ============================================

WITH product_sales AS (

    SELECT
        COALESCE(
            ct.category_english,
            p.product_category_name,
            'Uncategorized'
        ) AS category,

        oi.product_id,

        COUNT(*) AS units_sold,

        COUNT(DISTINCT oi.order_id) AS total_orders,

        SUM(oi.price) AS product_revenue

    FROM staging.order_items oi

    INNER JOIN staging.orders o
        ON oi.order_id = o.order_id

    INNER JOIN staging.products p
        ON oi.product_id = p.product_id

    LEFT JOIN staging.category_translation ct
        ON p.product_category_name =
           ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        COALESCE(
            ct.category_english,
            p.product_category_name,
            'Uncategorized'
        ),
        oi.product_id
),

ranked_products AS (

    SELECT
        category,
        product_id,
        units_sold,
        total_orders,
        product_revenue,

        RANK() OVER (
            PARTITION BY category
            ORDER BY product_revenue DESC
        ) AS product_rank

    FROM product_sales
)

SELECT
    category,
    product_id,
    units_sold,
    total_orders,
    ROUND(product_revenue, 2) AS product_revenue,
    product_rank

FROM ranked_products

WHERE product_rank <= 10

ORDER BY category, product_rank;
