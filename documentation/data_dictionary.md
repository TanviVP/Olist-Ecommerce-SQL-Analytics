# Olist E-Commerce Database — Data Dictionary

## 1. Project Overview

The database contains Brazilian e-commerce data covering customers, orders, products, sellers, payments, reviews and geographical information.

**Database:** `olist_ecommerce_analytics`  
**Schema:** `staging`  
**Platform:** PostgreSQL

## 2. Source Tables

### category_translation
Maps original Portuguese product category names to English translations.

| Column | Data type | Description |
|---|---|---|
| product_category_name | TEXT | Original product category |
| category_english | TEXT | English category translation |

### customers
Contains customer identifiers and location details.

| Column | Data type | Description |
|---|---|---|
| customer_id | TEXT | Customer record identifier |
| customer_unique_id | TEXT | Unique customer identifier across orders |
| zip_code | TEXT | Customer postal code |
| customer_city | TEXT | Customer city |
| customer_state | TEXT | Customer state |

### geolocation
Contains geographical coordinates associated with postal codes.

| Column | Data type | Description |
|---|---|---|
| zip_code | TEXT | Postal code |
| latitude | NUMERIC | Latitude coordinate |
| longitude | NUMERIC | Longitude coordinate |
| city | TEXT | City |
| state | TEXT | State |

### order_items
Contains product-level details for each order.

| Column | Data type | Description |
|---|---|---|
| order_id | TEXT | Associated order identifier |
| order_item_id | INTEGER | Item sequence within an order |
| product_id | TEXT | Product identifier |
| seller_id | TEXT | Seller identifier |
| shipping_limit_date | TIMESTAMP | Seller shipping deadline |
| price | NUMERIC | Item price |
| freight_value | NUMERIC | Freight charge |

### order_payments
Contains payment transaction details.

| Column | Data type | Description |
|---|---|---|
| order_id | TEXT | Associated order identifier |
| payment_sequential | INTEGER | Payment sequence within an order |
| payment_type | TEXT | Payment method |
| payment_installments | INTEGER | Number of instalments |
| payment_value | NUMERIC | Payment transaction value |

### order_reviews
Contains customer review information.

| Column | Data type | Description |
|---|---|---|
| review_id | TEXT | Review identifier |
| order_id | TEXT | Associated order identifier |
| review_score | INTEGER | Customer rating from 1 to 5 |
| review_comment_title | TEXT | Review title |
| review_comment_message | TEXT | Review text |
| review_creation_date | TIMESTAMP | Review creation timestamp |
| review_answer_timestamp | TIMESTAMP | Review response timestamp |

### orders
Contains order-level information and key order timestamps.

| Column | Data type | Description |
|---|---|---|
| order_id | TEXT | Unique order identifier |
| customer_id | TEXT | Customer record identifier |
| order_status | TEXT | Current or recorded order status |
| purchase_date | TIMESTAMP | Order purchase timestamp |
| approved_at | TIMESTAMP | Payment approval timestamp |
| delivered_carrier_date | TIMESTAMP | Handover to carrier timestamp |
| delivered_customer_date | TIMESTAMP | Customer delivery timestamp |
| estimated_delivery_date | TIMESTAMP | Estimated delivery timestamp |

### products
Contains product attributes and physical dimensions.

| Column | Data type | Description |
|---|---|---|
| product_id | TEXT | Product identifier |
| product_category_name | TEXT | Original product category |
| product_name_length | INTEGER | Product name character length |
| product_description_length | INTEGER | Product description character length |
| product_photos_qty | INTEGER | Number of product photos |
| product_weight_g | NUMERIC | Product weight in grams |
| product_length_cm | NUMERIC | Product length in centimetres |
| product_height_cm | NUMERIC | Product height in centimetres |
| product_width_cm | NUMERIC | Product width in centimetres |

### sellers
Contains seller identifiers and geographical details.

| Column | Data type | Description |
|---|---|---|
| seller_id | TEXT | Seller identifier |
| zip_code | TEXT | Seller postal code |
| seller_city | TEXT | Seller city |
| seller_state | TEXT | Seller state |

## 3. Analytical Views

### vw_customer_rfm

Customer-level dataset used for RFM analysis and segmentation.

| Column | Data type | Description |
|---|---|---|
| customer_unique_id | TEXT | Unique customer identifier |
| last_purchase_date | DATE | Most recent purchase date |
| frequency | BIGINT | Number of delivered orders |
| monetary_value | NUMERIC | Customer monetary contribution |
| recency_days | INTEGER | Days since last purchase relative to the dataset's latest purchase date |

### vw_monthly_revenue

Monthly sales aggregation used for revenue trend analysis.

| Column | Data type | Description |
|---|---|---|
| sales_month | DATE | Month of sales |
| monthly_revenue | NUMERIC | Sum of payment values |
| total_orders | BIGINT | Number of distinct delivered orders |

## 4. Key Relationships

- `orders.customer_id` → `customers.customer_id`
- `order_items.order_id` → `orders.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`
- `order_payments.order_id` → `orders.order_id`
- `order_reviews.order_id` → `orders.order_id`
- `products.product_category_name` → `category_translation.product_category_name`

The geolocation table can be associated with customer and seller records through postal codes.

## 5. Important Analytical Definitions

- **Monthly revenue:** Calculated from `order_payments.payment_value` for delivered orders.
- **Product revenue:** Calculated from `order_items.price`; freight is excluded.
- **Customer frequency:** Based on delivered orders.
- **Customer recency:** Calculated relative to the latest purchase date in the dataset, not the current date.
- **Delivery performance:** Evaluated using actual and estimated delivery timestamps where available.

## 6. Data Quality Notes

Data validation identified missing product attributes, untranslated product categories, a small number of invalid payment values and instalment counts, zero product weights, and inconsistent order timestamps.

These records were retained and documented rather than silently modified or deleted.