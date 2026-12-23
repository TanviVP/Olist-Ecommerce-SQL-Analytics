
-- ============================================
-- ANALYSIS 08: PARETO ANALYSIS
-- ============================================

WITH product_sales AS (

    SELECT
        oi.product_id,

        COALESCE(
            pct.category_english,
            p.product_category_name,
            'Unknown'
        ) AS product_category,

        SUM(oi.price) AS product_revenue

    FROM staging.order_items oi

    INNER JOIN staging.orders o
        ON oi.order_id = o.order_id

    LEFT JOIN staging.products p
        ON oi.product_id = p.product_id

    LEFT JOIN staging.category_translation pct
        ON p.product_category_name =
           pct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY
        oi.product_id,
        COALESCE(
            pct.category_english,
            p.product_category_name,
            'Unknown'
        )
),

ranked_products AS (

    SELECT
        product_id,
        product_category,
        product_revenue,

        ROW_NUMBER() OVER (
            ORDER BY product_revenue DESC, product_id
        ) AS product_rank,

        COUNT(*) OVER () AS total_products,

        SUM(product_revenue) OVER () AS total_revenue,

        SUM(product_revenue) OVER (
            ORDER BY product_revenue DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM product_sales
),

pareto_metrics AS (

    SELECT
        *,

        ROUND(
            100.0 * product_revenue /
            NULLIF(total_revenue, 0), 2
        ) AS individual_revenue_percentage,

        ROUND(
            100.0 * cumulative_revenue /
            NULLIF(total_revenue, 0), 2
        ) AS cumulative_revenue_percentage,

        ROUND(
            100.0 * product_rank /
            NULLIF(total_products, 0), 2
        ) AS cumulative_product_percentage

    FROM ranked_products
)

SELECT
    product_id,
    product_category,
    product_rank,

    ROUND(product_revenue::NUMERIC, 2)
        AS product_revenue,

    individual_revenue_percentage,
    cumulative_revenue_percentage,
    cumulative_product_percentage,

    CASE
        WHEN product_rank <= CEIL(total_products * 0.20)
            THEN 'Top 20% Products'
        ELSE 'Remaining 80% Products'
    END AS product_group

FROM pareto_metrics

ORDER BY product_rank;
