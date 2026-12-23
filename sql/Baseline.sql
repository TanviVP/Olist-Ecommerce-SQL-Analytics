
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

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'staging'
ORDER BY tablename, indexname;
