-- Customer & Sales Analysis Using SQL (Olist Brazilian E-Commerce Dataset)
-- MySQL 8.0
-- Note: customer_id is created per order. customer_unique_id identifies the person.
-- Note: sales and payment totals include all order statuses, unless stated.

-- Q1. Total unique customers
SELECT COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM olist_customers;

-- Q2. Total orders and delivered orders
SELECT COUNT(*) AS total_orders,
       COUNT(CASE WHEN order_status = 'delivered' THEN 1 END) AS delivered_orders,
       ROUND(COUNT(CASE WHEN order_status = 'delivered' THEN 1 END) * 100 / COUNT(*), 2)
           AS delivered_percentage
FROM olist_orders;

-- Q3. Total sales and freight
SELECT ROUND(SUM(price), 2) AS total_sales,
       ROUND(SUM(freight_value), 2) AS total_freight
FROM olist_order_items;

-- Q4. Orders by status
SELECT order_status, COUNT(*) AS total_orders
FROM olist_orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Q5. Payment value and order count by payment type
SELECT payment_type,
       ROUND(SUM(payment_value), 2) AS total_payment_value,
       COUNT(DISTINCT order_id) AS total_orders
FROM olist_order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

-- Q6. Top 10 highest-spending customers
SELECT c.customer_unique_id,
       ROUND(SUM(p.payment_value), 2) AS total_spending
FROM olist_customers c
JOIN olist_orders o ON o.customer_id = c.customer_id
JOIN olist_order_payments p ON p.order_id = o.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC
LIMIT 10;

-- Q7. Sales by product category
SELECT COALESCE(pr.product_category_name, 'unknown') AS category,
       ROUND(SUM(i.price), 2) AS total_sales
FROM olist_order_items i
JOIN olist_products pr ON pr.product_id = i.product_id
GROUP BY category
ORDER BY total_sales DESC;

-- Q8. Average amount paid per order, by payment type
SELECT payment_type,
       ROUND(SUM(payment_value) / COUNT(DISTINCT order_id), 2) AS average_per_order
FROM olist_order_payments
GROUP BY payment_type
ORDER BY average_per_order DESC;

-- Q9. Customers with more than one order
SELECT c.customer_unique_id, COUNT(o.order_id) AS order_count
FROM olist_customers c
JOIN olist_orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(o.order_id) > 1
ORDER BY order_count DESC;

-- Q10. Monthly sales trend
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
           SUM(i.price) AS total_sales
    FROM olist_orders o
    JOIN olist_order_items i ON i.order_id = o.order_id
    GROUP BY order_month
)
SELECT order_month, ROUND(total_sales, 2) AS total_sales
FROM monthly
ORDER BY order_month;

-- Q11. Customers with no delivered order
SELECT c.customer_unique_id, COUNT(o.order_id) AS total_orders
FROM olist_customers c
JOIN olist_orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(CASE WHEN o.order_status = 'delivered' THEN 1 END) = 0;

-- Q12. Top 5 categories by sales for each year
WITH ranked AS (
    SELECT YEAR(o.order_purchase_timestamp) AS order_year,
           COALESCE(pr.product_category_name, 'unknown') AS category,
           SUM(i.price) AS total_sales,
           ROW_NUMBER() OVER (
               PARTITION BY YEAR(o.order_purchase_timestamp)
               ORDER BY SUM(i.price) DESC
           ) AS rn
    FROM olist_orders o
    JOIN olist_order_items i ON i.order_id = o.order_id
    JOIN olist_products pr ON pr.product_id = i.product_id
    GROUP BY order_year, category
)
SELECT order_year, category, ROUND(total_sales, 2) AS total_sales
FROM ranked
WHERE rn <= 5
ORDER BY order_year, rn;

-- Q13. Customer purchase lifetime and total spending
SELECT c.customer_unique_id,
       MIN(o.order_purchase_timestamp) AS first_order_date,
       MAX(o.order_purchase_timestamp) AS latest_order_date,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(p.payment_value), 2) AS total_spending
FROM olist_customers c
JOIN olist_orders o ON o.customer_id = c.customer_id
JOIN olist_order_payments p ON p.order_id = o.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC;

-- Q14. Customers spending above the average
WITH spending AS (
    SELECT c.customer_unique_id, SUM(p.payment_value) AS total_spending
    FROM olist_customers c
    JOIN olist_orders o ON o.customer_id = c.customer_id
    JOIN olist_order_payments p ON p.order_id = o.order_id
    GROUP BY c.customer_unique_id
)
SELECT customer_unique_id, ROUND(total_spending, 2) AS total_spending
FROM spending
WHERE total_spending > (SELECT AVG(total_spending) FROM spending)
ORDER BY total_spending DESC;

-- Q15. Top 3 customers by spending in each state
WITH ranked AS (
    SELECT c.customer_state,
           c.customer_unique_id,
           SUM(p.payment_value) AS total_spending,
           RANK() OVER (
               PARTITION BY c.customer_state
               ORDER BY SUM(p.payment_value) DESC
           ) AS spending_rank
    FROM olist_customers c
    JOIN olist_orders o ON o.customer_id = c.customer_id
    JOIN olist_order_payments p ON p.order_id = o.order_id
    GROUP BY c.customer_state, c.customer_unique_id
)
SELECT customer_state, customer_unique_id,
       ROUND(total_spending, 2) AS total_spending, spending_rank
FROM ranked
WHERE spending_rank <= 3
ORDER BY customer_state, spending_rank;
