-- REUSABLE VIEWS
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT DATE_TRUNC('month', o.order_purchase_timestamp)::date AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(p.payment_value) AS revenue
FROM clean_orders o
JOIN order_payments p USING (order_id)
GROUP BY 1;

-- (vw_customer_rfm is created in analysis/03_rfm_segmentation.sql)

-- PERFORMANCE: run the BEFORE, create the indexes, run the AFTER, screenshot both.
-- BEFORE
EXPLAIN ANALYZE
SELECT s.seller_id, SUM(oi.price)
FROM order_items oi JOIN sellers s USING (seller_id)
WHERE oi.seller_id = (SELECT seller_id FROM order_items GROUP BY 1 ORDER BY COUNT(*) DESC LIMIT 1)
GROUP BY 1;

EXPLAIN ANALYZE
SELECT COUNT(*) FROM orders
WHERE order_purchase_timestamp BETWEEN '2018-01-01' AND '2018-03-31';

-- INDEXES
CREATE INDEX IF NOT EXISTS idx_order_items_seller   ON order_items(seller_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product  ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer      ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_ts   ON orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_reviews_order        ON order_reviews(order_id);
ANALYZE;

-- AFTER: re-run the two EXPLAIN ANALYZE queries above and compare execution time.
