-- Customer Repeat and Sales Loss Analysis using SQL
-- Tables: customers, orders, payments

-- 1. Top spending customer (JOIN)
SELECT c.customer_name, c.city, SUM(p.amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY c.customer_name, c.city
ORDER BY total_spent DESC;

-- 2. Repeat customers
SELECT c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_name
ORDER BY total_orders DESC;

-- 3. Loss making product
SELECT o.product, SUM(p.amount) AS sales, SUM(p.profit) AS profit
FROM orders o
JOIN payments p ON o.order_id = p.order_id
GROUP BY o.product
ORDER BY profit ASC;

-- 4. One time customers (CTE)
WITH order_count AS (
  SELECT customer_id, COUNT(*) AS total_orders
  FROM orders GROUP BY customer_id
)
SELECT c.customer_name, c.city
FROM customers c
JOIN order_count o ON c.customer_id = o.customer_id
WHERE o.total_orders = 1;

-- 5. Top customer in each city (Window Function)
SELECT * FROM (
  SELECT c.city, c.customer_name, SUM(p.amount) AS total_spent,
  RANK() OVER (PARTITION BY c.city ORDER BY SUM(p.amount) DESC) AS rnk
  FROM customers c
  JOIN orders o ON c.customer_id = o.customer_id
  JOIN payments p ON o.order_id = p.order_id
  GROUP BY c.city, c.customer_name
) t WHERE rnk = 1;
