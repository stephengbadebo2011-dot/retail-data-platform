
-- BUSINESS QUESTION 1:
-- What is the monthly revenue, and how does it compare with the previous month?

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(total_amount) AS total_revenue
    FROM staging.orders
    WHERE status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)
),

revenue_comparison AS (
    SELECT
        sales_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)

SELECT
    sales_month,
    total_revenue,
    previous_month_revenue,
    ROUND(
        (
            (total_revenue - previous_month_revenue)
            / NULLIF(previous_month_revenue, 0)
        ) * 100,
        2
    ) AS revenue_change_percentage
FROM revenue_comparison
ORDER BY sales_month;

-- Interpretation:
-- Monthly revenue increased by 833.65% in February compared with January.


-- BUSINESS QUESTION 2:
-- What are the top 5 products by revenue within each category?

WITH product_revenue AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(f.sales_amount) AS total_revenue
    FROM analytics.fact_order_items f
    INNER JOIN analytics.dim_product p
        ON f.product_key = p.product_key
    INNER JOIN staging.categories c
        ON p.category_id = c.category_id
    GROUP BY
        c.category_name,
        p.product_id,
        p.product_name
),

ranked_products AS (
    SELECT
        category_name,
        product_id,
        product_name,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_revenue
)

SELECT
    category_name,
    product_id,
    product_name,
    total_revenue,
    product_rank
FROM ranked_products
WHERE product_rank <= 5
ORDER BY category_name, product_rank;


-- INTERPRETATION:
-- The analysis identifies the five highest-revenue products
-- within each of the eight product categories, resulting in
-- 40 top-performing products across the store.


-- BUSINESS QUESTION 3:
-- What is each customer's lifetime value, and what tier do they belong to?

WITH customer_lifetime_value AS (
    SELECT
        dc.customer_key,
        dc.customer_id,
        dc.first_name,
        dc.last_name,
        SUM(f.sales_amount) AS lifetime_value
    FROM analytics.fact_order_items f
    INNER JOIN analytics.dim_customer dc
        ON f.customer_key = dc.customer_key
    INNER JOIN staging.orders o
        ON f.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY
        dc.customer_key,
        dc.customer_id,
        dc.first_name,
        dc.last_name
),

customer_ranking AS (
    SELECT
        *,
        NTILE(3) OVER (
            ORDER BY lifetime_value DESC
        ) AS customer_group
    FROM customer_lifetime_value
)

SELECT
    customer_id,
    first_name,
    last_name,
    lifetime_value,
    CASE
        WHEN customer_group = 1 THEN 'Gold'
        WHEN customer_group = 2 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customer_ranking
ORDER BY lifetime_value DESC;

-- Interpretation:
-- The analysis calculates the lifetime value of 291 customers
-- and classifies them into three tiers: Gold, Silver, and Bronze.
-- Each tier contains 97 customers, with Gold representing the
-- highest-value customers and Bronze representing the lowest.
-- The highest customer lifetime value is 525,765.

-- BUSINESS QUESTION 4:
-- What is the payment success rate by payment method?

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (
        WHERE payment_status = 'successful'
    ) AS successful_payments,
    ROUND(
        COUNT(*) FILTER (
            WHERE payment_status = 'successful'
        ) * 100.0 / COUNT(*),
        2
    ) AS success_rate_percentage
FROM staging.payments
GROUP BY payment_method
ORDER BY success_rate_percentage DESC;

-- Interpretation:
-- Pay on delivery has the highest payment success rate at 79.55%,
-- followed by bank transfer at 79.37%.
-- Card has the lowest success rate at 75.26%.
-- Overall, pay on delivery performs best among the five payment methods.


-- BUSINESS QUESTION 5:
-- How many new vs returning customers do we have each month?

WITH customer_first_purchase AS (
    SELECT
        customer_id,
        MIN(DATE_TRUNC('month', order_date)) AS first_purchase_month
    FROM staging.orders
    WHERE status = 'completed'
    GROUP BY customer_id
),

monthly_customer_activity AS (
    SELECT DISTINCT
        DATE_TRUNC('month', o.order_date) AS sales_month,
        o.customer_id,
        c.first_purchase_month
    FROM staging.orders o
    INNER JOIN customer_first_purchase c
        ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
)

SELECT
    sales_month,
    COUNT(DISTINCT CASE
        WHEN sales_month = first_purchase_month
        THEN customer_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN sales_month > first_purchase_month
        THEN customer_id
    END) AS returning_customers
FROM monthly_customer_activity
GROUP BY sales_month
ORDER BY sales_month;


-- Interpretation:
-- New customer purchases were highest in February, with 37 customers.
-- Returning customer activity increased over the months,
-- reaching its highest point in October with 66 customers.
-- From June onward, returning customers generally outnumbered
-- new customers, indicating increased repeat purchasing activity.
