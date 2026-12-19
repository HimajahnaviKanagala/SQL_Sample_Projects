CREATE DATABASE IF NOT EXISTS olist;

USE olist;

CREATE Table stg_customers (
    customer_id VARCHAR(40),
    customer_unique_id VARCHAR(40),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE Table stg_orders (
    order_id VARCHAR(40),
    customer_id VARCHAR(40),
    order_status VARCHAR(30),
    order_purchase_timestamp VARCHAR(30),
    order_approved_at VARCHAR(30),
    order_delivered_carrier_date VARCHAR(30),
    order_delivered_customer_date VARCHAR(30),
    order_estimated_delivery_date VARCHAR(30)
);

CREATE TABLE stg_order_items (
    order_id VARCHAR(40),
    order_item_id VARCHAR(10),
    product_id VARCHAR(40),
    seller_id VARCHAR(40),
    shipping_limit_date VARCHAR(30),
    price VARCHAR(20),
    freight_value VARCHAR(20)
);

CREATE TABLE stg_products (
    product_id VARCHAR(40),
    product_category_name VARCHAR(100),
    product_name_lenght VARCHAR(10),
    product_description_lenght VARCHAR(10),
    product_photos_qty VARCHAR(10),
    product_weight_g VARCHAR(10),
    product_length_cm VARCHAR(10),
    product_height_cm VARCHAR(10),
    product_width_cm VARCHAR(10)
);

CREATE TABLE stg_payments (
    order_id VARCHAR(40),
    payment_sequential VARCHAR(10),
    payment_type VARCHAR(30),
    payment_installments VARCHAR(10),
    payment_value VARCHAR(20)
);

CREATE TABLE stg_category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

SHOW TABLES;

SELECT COUNT(*) FROM stg_customers;
SELECT * FROM stg_customers LIMIT 5;
SELECT COUNT(*) FROM stg_products;
SELECT * FROM stg_products LIMIT 5;
SELECT COUNT(*) FROM stg_payments;
SELECT * FROM stg_payments LIMIT 5;
SELECT COUNT(*) FROM stg_orders;
SELECT * FROM stg_orders LIMIT 5;
SELECT COUNT(*) FROM stg_order_items;
SELECT * FROM stg_order_items LIMIT 5;
SELECT * FROM stg_category_translation;
SELECT COUNT(*) FROM stg_category_translation;

SELECT 'customers' AS t, COUNT(*) AS n FROM stg_customers
UNION ALL SELECT 'orders' , COUNT(*) FROM stg_orders
UNION ALL SELECT 'order_items', COUNT(*) FROM stg_order_items
UNION ALL SELECT 'products', COUNT(*) FROM stg_products
UNION ALL SELECT 'payments', COUNT(*) FROM stg_payments
UNION ALL SELECT 'translation', COUNT(*) FROM stg_category_translation;

SELECT COUNT(*) AS bad_order_ids FROM stg_orders WHERE order_id REGEXP 'E\\+' OR CHAR_LENGTH(order_id) <> 32;

CREATE TABLE customers (
    customer_id CHAR(32) PRIMARY KEY,
    customer_unique_id CHAR(32) NOT NULL,
    zip_prefix CHAR(5),
    city VARCHAR(100),
    state CHAR(2)
);

INSERT INTO customers 
SELECT TRIM(customer_id),
       TRIM(customer_unique_id),
       LPAD(TRIM(customer_zip_code_prefix), 5, '0'),
       LOWER(TRIM(customer_city)),
       UPPER(TRIM(customer_state))
FROM stg_customers;

CREATE TABLE orders (
    order_id CHAR(32) PRIMARY KEY,
    customer_id CHAR(32) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO orders
SELECT TRIM(order_id),
       TRIM(customer_id),
       LOWER(TRIM(order_status)),
       NULLIF(TRIM(order_purchase_timestamp), ''),
       NULLIF(TRIM(order_approved_at), ''),
       NULLIF(TRIM(order_delivered_carrier_date), ''),
       NULLIF(TRIM(order_delivered_customer_date), ''),
       NULLIF(TRIM(order_estimated_delivery_date), '')
FROM stg_orders;

SELECT COUNT(*) FROM orders;
SELECT COUNT(*) AS null_purchase_dates FROM orders WHERE order_purchase_timestamp IS NULL;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;
SELECT * FROM orders LIMIT 3;
SELECT * FROM customers LIMIT 3;
SELECT COUNT(*) FROM customers;

CREATE TABLE products(
    product_id CHAR(32) PRIMARY KEY,
    category_name VARCHAR(100),
    name_length INT,
    description_length INT,
    photos_qty INT,
    weight_g INT,
    length_cm INT,
    height_cm INT,
    width_cm INT
);

INSERT INTO products
SELECT TRIM(product_id),
       NULLIF(TRIM(product_category_name), ''),
       NULLIF(TRIM(product_name_lenght), ''),
       NULLIF(TRIM(product_description_lenght), ''),
       NULLIF(TRIM(product_photos_qty), ''),
       NULLIF(TRIM(product_weight_g), ''),
       NULLIF(TRIM(product_length_cm), ''),
       NULLIF(TRIM(product_height_cm), ''),
       NULLIF(TRIM(product_width_cm), '')
FROM stg_products;

SELECT COUNT(*) FROM products;

CREATE TABLE order_items (
    order_id             CHAR(32) NOT NULL,
    order_item_id        INT NOT NULL,
    product_id           CHAR(32) NOT NULL,
    seller_id            CHAR(32),
    shipping_limit_date  DATETIME,
    price                DECIMAL(10,2) NOT NULL,
    freight_value        DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO order_items
SELECT TRIM(order_id),
       TRIM(order_item_id),
       TRIM(product_id),
       TRIM(seller_id),
       NULLIF(TRIM(shipping_limit_date), ''),
       TRIM(price),
       TRIM(freight_value)
FROM stg_order_items;

CREATE TABLE order_payments (
    order_id              CHAR(32) NOT NULL,
    payment_sequential    INT NOT NULL,
    payment_type          VARCHAR(30),
    payment_installments  INT,
    payment_value         DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO order_payments
SELECT TRIM(order_id),
       TRIM(payment_sequential),
       LOWER(TRIM(payment_type)),
       TRIM(payment_installments),
       TRIM(payment_value)
FROM stg_payments;

CREATE TABLE category_translation (
    category_name VARCHAR(100) PRIMARY KEY,
    category_name_english VARCHAR(100)
);

INSERT INTO category_translation
SELECT TRIM(product_category_name), TRIM(product_category_name_english)
FROM stg_category_translation;

SELECT 'customers' AS t, COUNT(*) AS n FROM customers
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'payments',    COUNT(*) FROM order_payments
UNION ALL SELECT 'translation', COUNT(*) FROM category_translation;

SELECT order_status, COUNT(*) as n FROM orders GROUP BY order_status ORDER BY n DESC;