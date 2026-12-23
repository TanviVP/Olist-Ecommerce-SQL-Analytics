SELECT 'customers' AS table_name, COUNT(*) AS records
FROM raw.customers

UNION ALL

SELECT 'orders', COUNT(*)
FROM raw.orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw.order_items

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM raw.order_payments

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM raw.order_reviews

UNION ALL

SELECT 'products', COUNT(*)
FROM raw.products

UNION ALL

SELECT 'sellers', COUNT(*)
FROM raw.sellers

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM raw.geolocation

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM raw.product_category_name_translation

ORDER BY table_name;
-- Duplicate order IDs
SELECT order_id, COUNT(*)
FROM raw.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Duplicate customer IDs
SELECT customer_id, COUNT(*)
FROM raw.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Duplicate product IDs
SELECT product_id, COUNT(*)
FROM raw.products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Duplicate seller IDs
SELECT seller_id, COUNT(*)
FROM raw.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;
SELECT
    COUNT(*) FILTER (
        WHERE order_id IS NULL OR TRIM(order_id) = ''
    ) AS missing_order_ids,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL OR TRIM(customer_id) = ''
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE order_purchase_timestamp IS NULL
           OR TRIM(order_purchase_timestamp) = ''
    ) AS missing_purchase_dates,

    COUNT(*) FILTER (
        WHERE order_status IS NULL OR TRIM(order_status) = ''
    ) AS missing_order_status

FROM raw.orders;
SELECT
    review_score,
    COUNT(*) AS review_count
FROM raw.order_reviews
GROUP BY review_score
ORDER BY review_score;
SELECT
    COUNT(*) FILTER (
        WHERE price::NUMERIC < 0
    ) AS negative_prices,

    COUNT(*) FILTER (
        WHERE freight_value::NUMERIC < 0
    ) AS negative_freight,

    COUNT(*) FILTER (
        WHERE price IS NULL OR TRIM(price) = ''
    ) AS missing_prices

FROM raw.order_items;
SELECT COUNT(*) AS unmatched_customers
FROM raw.orders o
LEFT JOIN raw.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
SELECT COUNT(*) AS unmatched_products
FROM raw.order_items oi
LEFT JOIN raw.products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;
SELECT COUNT(*) AS unmatched_sellers
FROM raw.order_items oi
LEFT JOIN raw.sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- ==========================================
-- OLIST PROJECT
-- STEP 5: CREATE CLEAN STAGING TABLES
-- ==========================================

-- CUSTOMERS
DROP TABLE IF EXISTS staging.customers;

CREATE TABLE staging.customers AS
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(customer_unique_id) AS customer_unique_id,
    TRIM(customer_zip_code_prefix) AS zip_code,
    INITCAP(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM raw.customers;


-- ORDERS
DROP TABLE IF EXISTS staging.orders;

CREATE TABLE staging.orders AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(customer_id) AS customer_id,
    TRIM(order_status) AS order_status,
    NULLIF(TRIM(order_purchase_timestamp), '')::TIMESTAMP
        AS purchase_date,
    NULLIF(TRIM(order_approved_at), '')::TIMESTAMP
        AS approved_at,
    NULLIF(TRIM(order_delivered_carrier_date), '')::TIMESTAMP
        AS delivered_carrier_date,
    NULLIF(TRIM(order_delivered_customer_date), '')::TIMESTAMP
        AS delivered_customer_date,
    NULLIF(TRIM(order_estimated_delivery_date), '')::TIMESTAMP
        AS estimated_delivery_date
FROM raw.orders;


-- ORDER ITEMS
DROP TABLE IF EXISTS staging.order_items;

CREATE TABLE staging.order_items AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(order_item_id)::INTEGER AS order_item_id,
    TRIM(product_id) AS product_id,
    TRIM(seller_id) AS seller_id,
    NULLIF(TRIM(shipping_limit_date), '')::TIMESTAMP
        AS shipping_limit_date,
    NULLIF(TRIM(price), '')::NUMERIC(12,2) AS price,
    NULLIF(TRIM(freight_value), '')::NUMERIC(12,2)
        AS freight_value
FROM raw.order_items;


-- ORDER PAYMENTS
DROP TABLE IF EXISTS staging.order_payments;

CREATE TABLE staging.order_payments AS
SELECT
    TRIM(order_id) AS order_id,
    TRIM(payment_sequential)::INTEGER AS payment_sequential,
    TRIM(payment_type) AS payment_type,
    TRIM(payment_installments)::INTEGER AS payment_installments,
    NULLIF(TRIM(payment_value), '')::NUMERIC(12,2)
        AS payment_value
FROM raw.order_payments;


-- ORDER REVIEWS
DROP TABLE IF EXISTS staging.order_reviews;

CREATE TABLE staging.order_reviews AS
SELECT
    TRIM(review_id) AS review_id,
    TRIM(order_id) AS order_id,
    NULLIF(TRIM(review_score), '')::INTEGER AS review_score,
    review_comment_title,
    review_comment_message,
    NULLIF(TRIM(review_creation_date), '')::TIMESTAMP
        AS review_creation_date,
    NULLIF(TRIM(review_answer_timestamp), '')::TIMESTAMP
        AS review_answer_timestamp
FROM raw.order_reviews;


-- PRODUCTS
DROP TABLE IF EXISTS staging.products;

CREATE TABLE staging.products AS
SELECT
    TRIM(product_id) AS product_id,
    TRIM(product_category_name) AS product_category_name,
    NULLIF(TRIM(product_name_lenght), '')::INTEGER
        AS product_name_length,
    NULLIF(TRIM(product_description_lenght), '')::INTEGER
        AS product_description_length,
    NULLIF(TRIM(product_photos_qty), '')::INTEGER
        AS product_photos_qty,
    NULLIF(TRIM(product_weight_g), '')::NUMERIC
        AS product_weight_g,
    NULLIF(TRIM(product_length_cm), '')::NUMERIC
        AS product_length_cm,
    NULLIF(TRIM(product_height_cm), '')::NUMERIC
        AS product_height_cm,
    NULLIF(TRIM(product_width_cm), '')::NUMERIC
        AS product_width_cm
FROM raw.products;


-- SELLERS
DROP TABLE IF EXISTS staging.sellers;

CREATE TABLE staging.sellers AS
SELECT
    TRIM(seller_id) AS seller_id,
    TRIM(seller_zip_code_prefix) AS zip_code,
    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state
FROM raw.sellers;


-- CATEGORY TRANSLATION
DROP TABLE IF EXISTS staging.category_translation;

CREATE TABLE staging.category_translation AS
SELECT
    TRIM(product_category_name) AS product_category_name,
    TRIM(product_category_name_english) AS category_english
FROM raw.product_category_name_translation;


-- GEOLOCATION
DROP TABLE IF EXISTS staging.geolocation;

CREATE TABLE staging.geolocation AS
SELECT
    TRIM(geolocation_zip_code_prefix) AS zip_code,
    NULLIF(TRIM(geolocation_lat), '')::NUMERIC AS latitude,
    NULLIF(TRIM(geolocation_lng), '')::NUMERIC AS longitude,
    INITCAP(TRIM(geolocation_city)) AS city,
    UPPER(TRIM(geolocation_state)) AS state
FROM raw.geolocation;
SELECT 'customers' AS table_name, COUNT(*) AS records
FROM staging.customers

UNION ALL

SELECT 'orders', COUNT(*) FROM staging.orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM staging.order_items

UNION ALL

SELECT 'order_payments', COUNT(*) FROM staging.order_payments

UNION ALL

SELECT 'order_reviews', COUNT(*) FROM staging.order_reviews

UNION ALL

SELECT 'products', COUNT(*) FROM staging.products

UNION ALL

SELECT 'sellers', COUNT(*) FROM staging.sellers

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM staging.category_translation

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM staging.geolocation;