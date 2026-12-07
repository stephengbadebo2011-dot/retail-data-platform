# Retail Data Platform — Business Analysis

-- Project: Retail Data Platform
-- Database: PostgreSQL (Supabase)
-- Purpose: Answer retail business questions using SQL

/* =========================================================
   1. CUSTOMER-LEVEL SUMMARY
   Combine customer information with order activity.
   ========================================================= */

SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    c.segment,
    COUNT(o.order_id) AS total_orders,
    SUM(
        CASE
            WHEN o.order_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_orders,
    SUM(
        CASE
            WHEN o.order_status = 'Completed'
            THEN o.total_amount
            ELSE 0
        END
    ) AS completed_spending
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.region,
    c.segment
ORDER BY completed_spending DESC;


/* =========================================================
   2. COMPLETED ORDERS AND SPENDING USING CASE
   Calculate completed order count and spending per customer.
   ========================================================= */

SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(
        CASE
            WHEN order_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_orders,
    SUM(
        CASE
            WHEN order_status = 'Completed'
            THEN total_amount
            ELSE 0
        END
    ) AS completed_spending
FROM orders
GROUP BY customer_id
ORDER BY completed_spending DESC;


/* =========================================================
   3. HIGH-VALUE CUSTOMERS
   At least 5 completed orders and spending above 1,500,000.
   ========================================================= */

SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    COUNT(o.order_id) AS completed_orders,
    SUM(o.total_amount) AS completed_spending
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.region
HAVING
    COUNT(o.order_id) >= 5
    AND SUM(o.total_amount) > 1500000
ORDER BY completed_spending DESC;


/* =========================================================
   4. AVERAGE COMPLETED SALES BY PRODUCT CATEGORY
   Include completed order count and total sales.
   ========================================================= */

SELECT
    p.category,
    AVG(o.total_amount) AS average_completed_order_amount,
    COUNT(o.order_id) AS completed_orders,
    SUM(o.total_amount) AS total_completed_sales
FROM orders AS o
JOIN products AS p
    ON o.product_id = p.product_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY average_completed_order_amount DESC;


/* =========================================================
   5. LAGOS AND ABUJA SALES ANALYSIS
   Calculate completed orders and sales for both regions.
   ========================================================= */

SELECT
    c.region,
    COUNT(o.order_id) AS completed_orders,
    SUM(o.total_amount) AS total_sales
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE
    o.order_status = 'Completed'
    AND c.region IN ('Lagos', 'Abuja')
GROUP BY c.region
ORDER BY total_sales DESC;


/* =========================================================
   6(a). CREATE CUSTOMER SPENDING VIEW
   Save customer completed-order and spending summary.
   ========================================================= */

CREATE OR REPLACE VIEW customer_spending AS
SELECT
    c.customer_id,
    c.customer_name,
    c.region,
    COUNT(o.order_id) AS completed_orders,
    COALESCE(SUM(o.total_amount), 0) AS completed_spending
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
    AND o.order_status = 'Completed'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.region;


/* =========================================================
   6(b). ACCESS CUSTOMER SPENDING VIEW
   ========================================================= */

SELECT *
FROM customer_spending
ORDER BY completed_spending DESC;


/* =========================================================
   7(a). CREATE CATEGORY SALES VIEW
   Summarise completed sales by product category.
   ========================================================= */

CREATE OR REPLACE VIEW category_sales AS
SELECT
    p.category,
    COUNT(o.order_id) AS completed_orders,
    SUM(o.total_amount) AS total_sales,
    AVG(o.total_amount) AS average_order_amount
FROM orders AS o
JOIN products AS p
    ON o.product_id = p.product_id
WHERE o.order_status = 'Completed'
GROUP BY p.category;


/* =========================================================
   7(b). ACCESS CATEGORY SALES VIEW
   ========================================================= */

SELECT *
FROM category_sales
ORDER BY total_sales DESC;


/* =========================================================
   8(a). CREATE CUSTOMER SPENDING FUNCTION
   Accept a customer ID and return completed spending.
   ========================================================= */

CREATE OR REPLACE FUNCTION get_customer_spending(
    input_customer_id INT
)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT COALESCE(SUM(total_amount), 0)
    FROM orders
    WHERE customer_id = input_customer_id
      AND order_status = 'Completed';
$$;


/* =========================================================
   8(b). CALL CUSTOMER SPENDING FUNCTION
   Replace 1 with the customer ID you want to check.
   ========================================================= */

SELECT get_customer_spending(1);
