
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE indexname IN (
    'idx_orders_order_id',
    'idx_payments_order_id'
);
ANALYZE staging.orders;
ANALYZE staging.order_payments;
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;
SHOW work_mem;
SET work_mem = '64MB';SHOW work_mem;
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

EXPLAIN (ANALYZE, BUFFERS)
WITH payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment
    FROM staging.order_payments
    GROUP BY order_id
)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.order_payment)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN payment_summary p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;
WITH payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment
    FROM staging.order_payments
    GROUP BY order_id
)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.order_payment)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN payment_summary p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

WITH original_query AS (
    SELECT
        DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
        ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM staging.orders o
    JOIN staging.order_payments p
        ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),

optimized_query AS (
    SELECT
        DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
        ROUND(SUM(p.order_payment)::NUMERIC, 2) AS monthly_revenue,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM staging.orders o
    JOIN (
        SELECT
            order_id,
            SUM(payment_value) AS order_payment
        FROM staging.order_payments
        GROUP BY order_id
    ) p
        ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)

SELECT
    COALESCE(a.sales_month, b.sales_month) AS sales_month,
    a.monthly_revenue AS original_revenue,
    b.monthly_revenue AS optimized_revenue,
    a.total_orders AS original_orders,
    b.total_orders AS optimized_orders
FROM original_query a
FULL OUTER JOIN optimized_query b
    ON a.sales_month = b.sales_month
WHERE
    a.monthly_revenue IS DISTINCT FROM b.monthly_revenue
    OR a.total_orders IS DISTINCT FROM b.total_orders
ORDER BY sales_month;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

EXPLAIN (ANALYZE, BUFFERS)
WITH payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment
    FROM staging.order_payments
    GROUP BY order_id
)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.order_payment)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN payment_summary p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    DATE_TRUNC('month', o.purchase_date)::DATE AS sales_month,
    ROUND(SUM(p.payment_value)::NUMERIC, 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM staging.orders o
JOIN staging.order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;
