
SELECT
    'orders' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS null_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
    COUNT(*) FILTER (WHERE purchase_date IS NULL) AS null_purchase_date,
    COUNT(*) FILTER (WHERE order_status IS NULL) AS null_order_status
FROM staging.orders

UNION ALL

SELECT
    'customers',
    COUNT(*),
    COUNT(*) FILTER (WHERE customer_id IS NULL),
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL),
    COUNT(*) FILTER (WHERE customer_city IS NULL),
    COUNT(*) FILTER (WHERE customer_state IS NULL)
FROM staging.customers

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(*) FILTER (WHERE product_id IS NULL),
    COUNT(*) FILTER (WHERE seller_id IS NULL),
    COUNT(*) FILTER (WHERE price IS NULL)
FROM staging.order_items

UNION ALL

SELECT
    'order_payments',
    COUNT(*),
    COUNT(*) FILTER (WHERE order_id IS NULL),
    COUNT(*) FILTER (WHERE payment_value IS NULL),
    COUNT(*) FILTER (WHERE payment_type IS NULL),
    COUNT(*) FILTER (WHERE payment_installments IS NULL)
FROM staging.order_payments

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(*) FILTER (WHERE product_id IS NULL),
    COUNT(*) FILTER (WHERE product_category_name IS NULL),
    COUNT(*) FILTER (WHERE product_weight_g IS NULL),
    COUNT(*) FILTER (WHERE product_length_cm IS NULL)
FROM staging.products

UNION ALL

SELECT
    'sellers',
    COUNT(*),
    COUNT(*) FILTER (WHERE seller_id IS NULL),
    COUNT(*) FILTER (WHERE seller_city IS NULL),
    COUNT(*) FILTER (WHERE seller_state IS NULL),
    COUNT(*) FILTER (WHERE seller_zip_code_prefix IS NULL)
FROM staging.sellers;
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'staging'
  AND table_name = 'sellers'
ORDER BY ordinal_position;
SELECT
    'sellers',
    COUNT(*),
    COUNT(*) FILTER (WHERE seller_id IS NULL),
    COUNT(*) FILTER (WHERE seller_city IS NULL),
    COUNT(*) FILTER (WHERE seller_state IS NULL),
    COUNT(*) FILTER (WHERE zip_code IS NULL)
FROM staging.sellers;
SELECT 'orders' AS table_name,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id) AS unique_ids
FROM staging.orders

UNION ALL

SELECT 'customers',
       COUNT(*),
       COUNT(DISTINCT customer_id)
FROM staging.customers

UNION ALL

SELECT 'products',
       COUNT(*),
       COUNT(DISTINCT product_id)
FROM staging.products

UNION ALL

SELECT 'sellers',
       COUNT(*),
       COUNT(DISTINCT seller_id)
FROM staging.sellers;
SELECT
    'orders_customer' AS relationship,
    COUNT(*) AS unmatched_records
FROM staging.orders o
LEFT JOIN staging.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'items_orders',
    COUNT(*)
FROM staging.order_items oi
LEFT JOIN staging.orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'items_products',
    COUNT(*)
FROM staging.order_items oi
LEFT JOIN staging.products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'items_sellers',
    COUNT(*)
FROM staging.order_items oi
LEFT JOIN staging.sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'payments_orders',
    COUNT(*)
FROM staging.order_payments op
LEFT JOIN staging.orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL;
SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE approved_date < purchase_date
    ) AS approval_before_purchase,

    COUNT(*) FILTER (
        WHERE delivered_carrier_date < approved_date
    ) AS carrier_before_approval,

    COUNT(*) FILTER (
        WHERE delivered_customer_date < delivered_carrier_date
    ) AS customer_delivery_before_carrier,

    COUNT(*) FILTER (
        WHERE estimated_delivery_date < purchase_date
    ) AS estimated_date_before_purchase

FROM staging.orders;
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'staging'
  AND table_name = 'orders'
  AND (
      column_name LIKE '%date%'
      OR column_name LIKE '%at%'
  )
ORDER BY ordinal_position;
SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE approved_at < purchase_date
    ) AS approval_before_purchase,

    COUNT(*) FILTER (
        WHERE delivered_carrier_date < approved_at
    ) AS carrier_before_approval,

    COUNT(*) FILTER (
        WHERE delivered_customer_date < delivered_carrier_date
    ) AS customer_delivery_before_carrier,

    COUNT(*) FILTER (
        WHERE estimated_delivery_date < purchase_date
    ) AS estimated_date_before_purchase

FROM staging.orders;
SELECT
    order_id,
    order_status,
    purchase_date,
    approved_at,
    delivered_carrier_date,
    delivered_customer_date
FROM staging.orders
WHERE delivered_carrier_date < approved_at
ORDER BY delivered_carrier_date
LIMIT 20;
SELECT
    order_status,
    COUNT(*) AS anomaly_count
FROM staging.orders
WHERE delivered_carrier_date < approved_at
GROUP BY order_status
ORDER BY anomaly_count DESC;
SELECT
    order_id,
    order_status,
    purchase_date,
    approved_at,
    delivered_carrier_date,
    delivered_customer_date
FROM staging.orders
WHERE delivered_customer_date < delivered_carrier_date
ORDER BY delivered_customer_date
LIMIT 25;
SELECT
    COUNT(*) FILTER (
        WHERE delivered_carrier_date < approved_at
    ) AS carrier_before_approval,

    COUNT(*) FILTER (
        WHERE delivered_customer_date < delivered_carrier_date
    ) AS customer_before_carrier,

    COUNT(*) FILTER (
        WHERE delivered_carrier_date < approved_at
          AND delivered_customer_date < delivered_carrier_date
    ) AS both_anomalies,

    COUNT(*) FILTER (
        WHERE delivered_carrier_date < approved_at
           OR delivered_customer_date < delivered_carrier_date
    ) AS total_affected_orders

FROM staging.orders;
SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE price <= 0
    ) AS zero_or_negative_prices,

    COUNT(*) FILTER (
        WHERE freight_value < 0
    ) AS negative_freight,

    COUNT(*) FILTER (
        WHERE price IS NULL
    ) AS missing_prices,

    COUNT(*) FILTER (
        WHERE freight_value IS NULL
    ) AS missing_freight

FROM staging.order_items;
SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE payment_value <= 0
    ) AS zero_or_negative_payments,

    COUNT(*) FILTER (
        WHERE payment_installments <= 0
    ) AS invalid_installments,

    COUNT(*) FILTER (
        WHERE payment_value IS NULL
    ) AS missing_payment_values,

    COUNT(*) FILTER (
        WHERE payment_type IS NULL
    ) AS missing_payment_types

FROM staging.order_payments;
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM staging.order_payments
WHERE payment_value <= 0
   OR payment_installments <= 0
ORDER BY payment_value;
SELECT
    payment_type,
    COUNT(*) AS transaction_count,
    COUNT(*) FILTER (
        WHERE payment_value = 0
    ) AS zero_value_count,
    COUNT(*) FILTER (
        WHERE payment_installments <= 0
    ) AS invalid_installment_count,
    ROUND(
        SUM(payment_value)::NUMERIC,
        2
    ) AS total_payment_value
FROM staging.order_payments
GROUP BY payment_type
ORDER BY transaction_count DESC;
SELECT
    COUNT(*) AS total_products,

    COUNT(*) FILTER (
        WHERE product_weight_g <= 0
    ) AS invalid_weight,

    COUNT(*) FILTER (
        WHERE product_length_cm <= 0
    ) AS invalid_length,

    COUNT(*) FILTER (
        WHERE product_height_cm <= 0
    ) AS invalid_height,

    COUNT(*) FILTER (
        WHERE product_width_cm <= 0
    ) AS invalid_width

FROM staging.products;
SELECT
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM staging.products
WHERE product_weight_g <= 0;
SELECT
    COUNT(*) AS total_products,

    COUNT(*) FILTER (
        WHERE p.product_category_name IS NULL
    ) AS missing_category,

    COUNT(*) FILTER (
        WHERE p.product_category_name IS NOT NULL
          AND ct.product_category_name IS NULL
    ) AS untranslated_category,

    COUNT(*) FILTER (
        WHERE ct.category_english IS NULL
    ) AS missing_english_translation

FROM staging.products p
LEFT JOIN staging.category_translation ct
    ON p.product_category_name = ct.product_category_name;
	SELECT
    p.product_category_name,
    COUNT(*) AS product_count
FROM staging.products p
LEFT JOIN staging.category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND ct.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY product_count DESC;
SELECT
    COUNT(*) AS total_reviews,

    COUNT(*) FILTER (
        WHERE review_score < 1 OR review_score > 5
    ) AS invalid_review_scores,

    COUNT(*) FILTER (
        WHERE review_score IS NULL
    ) AS missing_review_scores,

    COUNT(DISTINCT review_score) AS distinct_scores

FROM staging.order_reviews;
SELECT
    COUNT(*) AS total_reviews,
    COUNT(*) FILTER (
        WHERE o.order_id IS NULL
    ) AS unmatched_order_reviews
FROM staging.order_reviews r
LEFT JOIN staging.orders o
    ON r.order_id = o.order_id;