
WITH product_sales AS (

    SELECT
        oi.product_id,
        SUM(oi.price) AS product_revenue

    FROM staging.order_items oi

    JOIN staging.orders o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY oi.product_id
),

ranked_products AS (

    SELECT
        product_id,
        product_revenue,

        ROW_NUMBER() OVER (
            ORDER BY product_revenue DESC, product_id
        ) AS product_rank,

        SUM(product_revenue) OVER () AS total_revenue,

        COUNT(*) OVER () AS total_products,

        SUM(product_revenue) OVER (
            ORDER BY product_revenue DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM product_sales
),

metrics AS (

    SELECT *,
        100.0 * cumulative_revenue /
        NULLIF(total_revenue, 0) AS cumulative_pct

    FROM ranked_products
)

SELECT

    MAX(total_products) AS total_products,

    CEIL(MAX(total_products) * 0.20)
        AS top_20_percent_product_count,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN product_rank <=
                     CEIL(total_products * 0.20)
                THEN product_revenue
                ELSE 0
            END
        ) / MAX(total_revenue), 2
    ) AS top_20_revenue_percentage,

    MIN(product_rank) FILTER (
        WHERE cumulative_pct >= 80
    ) AS products_needed_for_80_percent_revenue,

    ROUND(
        100.0 * MIN(product_rank) FILTER (
            WHERE cumulative_pct >= 80
        ) / MAX(total_products), 2
    ) AS product_percentage_for_80_percent_revenue

FROM metrics;
