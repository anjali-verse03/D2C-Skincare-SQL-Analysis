CREATE TABLE customers(
customer_id VARCHAR(20) PRIMARY KEY,
customer_name VARCHAR(100),
city VARCHAR(50),
state VARCHAR(50),
gender VARCHAR(10),
age_group VARCHAR(20),
signup_date DATE,
acquisition_channel VARCHAR(50)
);

SELECT * FROM customers


CREATE TABLE orders(
order_id VARCHAR(20) PRIMARY KEY,
customer_id VARCHAR(20),
orde_date DATE,
order_status VARCHAR(20),
payment_method VARCHAR(20),
sales_channel VARCHAR(20),
gross_amount NUMERIC(10,2),
discount_amount NUMERIC(10,2),
shipping_fee NUMERIC(10,2),
final_amount NUMERIC(10,2),
deliverd_date DATE
);


SELECT * FROM orders

--REVENUE ANALYSIS--

SELECT 
COUNT(*) AS total_count,
SUM(final_amount) AS total_revenue FROM Orders
WHERE order_status = 'Delivered';


SELECT 
TO_CHAR(orde_date,'YYYY-MM') AS month,
COUNT(*) AS total_orders,
SUM(final_amount) AS monthly_revenue
FROM orders
WHERE order_status ='Delivered'
GROUP BY month
ORDER BY month;


--payment method--
SELECT
payment_method,
COUNT(*) AS total_orders,
SUM(final_amount) AS revenue 
FROM orders
WHERE order_status = 'Delivered'
GROUP BY payment_method
ORDER BY revenue DESC;


SELECT
sales_channel,
COUNT(*) AS total_orders,
SUM(final_amount) as revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY sales_channel
ORDER BY revenue DESC;


--AVERAGE ORDER VALUE--
SELECT
ROUND(AVG(final_amount),2) AS average_order_valu,
SUM(final_amount) AS total_revenue,
COUNT(*) AS total_orders 
FROM orders
WHERE order_status ='Delivered';



SELECT
SUM(gross_amount) AS total_gross,
SUM(discount_amount) AS total_discount,
SUM(final_amount) AS total_revenue,
ROUND (SUM(discount_amount) * 100.0 /SUM(gross_amount), 2) AS discount_percent
FROM orders
WHERE order_status = 'Delivered';


--RETURN RATE ANALYSIS--
--OVERALL RETURN--
SELECT
order_status, 
COUNT(*) AS total_orders,
ROUND(COUNT(*)*100.0/(SELECT COUNT(*) FROM orders),2) AS percentage
FROM Orders
GROUP BY order_status
ORDER BY total_orders DESC;


SELECT 
payment_method,
COUNT(*) AS total_orders,
SUM(CASE WHEN order_status='Returned' THEN 1 ELSE 0 END) AS returned_orders,
ROUND(SUM(CASE WHEN order_status ='Returned' THEN 1 ELSE 0 END )*100.0/ COUNT(*), 2) AS return_rate_percent
FROM orders
GROUP BY payment_method
ORDER BY return_rate_percent DESC;



SELECT
sales_channel,
count(*) AS total_orders,
COUNT(*) FILTER(WHERE order_status IN ('Returned','Cancelled')) AS cancelled_returened,
ROUND(COUNT(*) FILTER (WHERE order_status IN ('Returned', 'Cancelled')) * 100.0/ COUNT(*), 2) AS loss_percent
FROM Orders
GROUP BY sales_channel
ORDER BY loss_percent DESC;


--ORDER STATUS--
SELECT
order_status,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

--CUSTOMER SEGMENTATION--
SELECT
city,
COUNT(*) AS total_customers
FROM customers 
GROUP BY city
ORDER BY total_customers DESC
LIMIT 10;



SELECT 
c.city,
COUNT(o.order_id) AS total_orders,
ROUND(SUM(o.final_amount),2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.city 
ORDER BY total_revenue DESC
limit 10;


SELECT 
c.age_group,
COUNT(o.order_id) AS total_orders,
ROUND(SUM(o.final_amount),2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.age_group
ORDER BY total_revenue DESC
LIMIT 10;



SELECT 
c.gender,
COUNT(o.order_id) AS total_orders,
ROUND(SUM(o.final_amount),2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status ='Delivered'
GROUP BY c.gender
ORDER BY total_revenue DESC;



SELECT 
c.acquisition_channel,
COUNT(o.order_id) AS total_orders,
ROUND(SUM(o.final_amount),2) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.acquisition_channel
ORDER BY total_revenue DESC;



CREATE TABLE order_items(
order_item_id VARCHAR(20) PRIMARY KEY,
Order_id VARCHAR(20),
product_id VARCHAR(20),
quantity INT,
unit_price NUMERIC(10,2),
discount_pct NUMERIC(5,2),
item_total NUMERIC(10,2)
);

SELECT * FROM order_items


CREATE TABLE products(
product_id VARCHAR(20) PRIMARY KEY,
product_name VARCHAR(100),
category VARCHAR(50),
concern VARCHAR(50),
skin_type VARCHAR(50),
key_ingredient VARCHAR(100),
size VARCHAR(20),
mrp VARCHAR(20),
cost_price VARCHAR(20),
stock_qty VARCHAR(20),
launch_date VARCHAR(20)
);

SELECT * FROM products

--PRODUCT PROFITABILITY--

--TOP PRODUCT--
SELECT 
p.product_name,
p.category,
SUM(oi.quantity) AS total__qty_sold,
ROUND(SUM(oi.item_total),2) AS total_revenue,
ROUND(SUM(oi.item_total - oi.quantity * p.cost_price::NUMERIC), 2) AS total_profit
FROM products p
join order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;


--PRODUCT CATEGORY--
SELECT 
p.category,
SUM(oi.quantity) AS total__qty_sold,
ROUND(SUM(oi.item_total),2) AS total_revenue,
ROUND(SUM(oi.item_total - oi.quantity * p.cost_price::NUMERIC), 2) AS total_profit
FROM products p
join order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_revenue DESC


--ON THE BASIS OF MONTH--
SELECT
TO_CHAR(o.orde_date::DATE,'YYYY-MM') AS month,
COUNT(DISTINCT o.order_id) AS total_orders,
ROUND(SUM(oi.item_total),2) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month
ORDER BY total_revenue DESC;


--ON TH EBASIS THE CITIES--
SELECT
c.city,
COUNT(DISTINCT o.order_id) AS total_orders,
ROUND(SUM(oi.item_total),2) AS total_revenue
FROM customers c
JOIN Orders o ON c.customer_id:: TEXT =o.customer_id::TEXT
JOIN order_items oi ON o.order_id::TEXT = oi.order_id::TEXT
GROUP BY c.city
ORDER BY total_revenue DESC
LIMIT 10;

--ON THE BASIS OF PAYMENTT METHOD--
SELECT
o.payment_method,
COUNT(DISTINCT o.order_id) AS total_orders,
ROUND(SUM(oi.item_total),2) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id:: TEXT = oi.order_id:: TEXT
GROUP BY o.payment_method
ORDER BY total_revenue DESC;



