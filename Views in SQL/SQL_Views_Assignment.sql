USE hardware_store;

-- 1. Total revenue by customer
CREATE OR REPLACE VIEW customer_revenue AS
SELECT c.name AS customer_name,
       SUM(o.amount) AS total_revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name;

-- 2. Customers with at least 3 orders
CREATE OR REPLACE VIEW customers_with_3_orders AS
SELECT c.name AS customer_name,
       COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) >= 3;

-- 3. Average order value per customer
CREATE OR REPLACE VIEW customer_avg_order_value AS
SELECT c.name AS customer_name,
       ROUND(AVG(o.amount), 2) AS average_amount
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name;

-- 4. Total revenue by product
CREATE OR REPLACE VIEW product_revenue AS
SELECT p.product_name,
       SUM(o.amount) AS total_revenue
FROM products p
JOIN orders o ON o.product_id = p.product_id
GROUP BY p.product_id, p.product_name;

-- 5. Total quantity sold by product
CREATE OR REPLACE VIEW product_quantity_sold AS
SELECT p.product_name,
       SUM(o.quantity) AS total_quantity_sold
FROM products p
JOIN orders o ON o.product_id = p.product_id
GROUP BY p.product_id, p.product_name;

-- 6. Number of orders per day
CREATE OR REPLACE VIEW daily_order_count AS
SELECT order_date,
       COUNT(*) AS order_count
FROM orders
GROUP BY order_date;

-- 7. Total sales per day
CREATE OR REPLACE VIEW daily_sales AS
SELECT order_date,
       SUM(amount) AS daily_sales_amount
FROM orders
GROUP BY order_date;

-- 8. Total payments by payment method
CREATE OR REPLACE VIEW payments_by_method AS
SELECT payment_method,
       SUM(payment_amount) AS total_collected
FROM payments
GROUP BY payment_method;

-- 9. Total payments per day
CREATE OR REPLACE VIEW daily_payments AS
SELECT payment_date,
       SUM(payment_amount) AS total_payment_amount
FROM payments
GROUP BY payment_date;

-- 10. Shipment summary by carrier
CREATE OR REPLACE VIEW carrier_shipment_summary AS
SELECT carrier AS carrier_name,
       COUNT(*) AS shipment_count,
       MIN(shipping_date) AS first_shipping_date,
       MAX(shipping_date) AS last_shipping_date
FROM shipments
GROUP BY carrier;

-- Bonus 1. Orders with shipping status
CREATE OR REPLACE VIEW order_shipping_status AS
SELECT o.order_id,
       c.name AS customer_name,
       o.order_date,
       CASE
           WHEN s.shipment_id IS NOT NULL THEN 'shipped'
           ELSE 'not_shipped'
       END AS shipped_status
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN shipments s ON s.order_id = o.order_id;

-- Bonus 2. Product price band
CREATE OR REPLACE VIEW product_price_band AS
SELECT product_name,
       price,
       CASE
           WHEN price < 100 THEN 'budget'
           WHEN price < 500 THEN 'standard'
           ELSE 'premium'
       END AS price_band
FROM products;
