
-- Question 1: Monthly Sales Analysis How do monthly sales and revenue change over time?

SELECT
    STRFTIME('%Y-%m', o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.price), 2) AS total_revenue
FROM olist_orders_dataset AS o
JOIN olist_order_items_dataset AS i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;


-- Question 2: Top Product Categories Which product categories generate the highest revenue?

SELECT
    p.product_category_name AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(i.price), 2) AS total_revenue
FROM olist_order_items_dataset AS i
JOIN olist_products_dataset AS p
    ON i.product_id = p.product_id
JOIN olist_orders_dataset AS o
    ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;


-- Question 3: Average Order Value by Region Which regions have the highest average order value?

SELECT
    c.customer_state AS region,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.price), 2) AS total_revenue,
    ROUND(
        SUM(i.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM olist_customers_dataset AS c
JOIN olist_orders_dataset AS o
    ON c.customer_id = o.customer_id
JOIN olist_order_items_dataset AS i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_order_value DESC
LIMIT 10;


-- Question 4: Repeat Customers What percentage of customers make repeat purchases?

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist_customers_dataset AS c
    JOIN olist_orders_dataset AS o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1
        THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        100.0 * SUM(CASE WHEN order_count > 1
        THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS repeat_customer_rate
FROM customer_orders;


-- Question 5: Payment Methods Which payment methods are most frequently used?

SELECT
    payment_type,
    COUNT(*) AS total_payments,
    ROUND(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM olist_order_payments_dataset), 2
    ) AS percentage,
    ROUND(SUM(payment_value), 2) AS total_value
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payments DESC;


-- Question 6: Delivery Performance Which regions have the longest delivery times?

SELECT
    c.customer_state AS region,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(
        JULIANDAY(o.order_delivered_customer_date) -
        JULIANDAY(o.order_purchase_timestamp)
    ), 2) AS avg_delivery_days,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN JULIANDAY(o.order_delivered_customer_date)
                     > JULIANDAY(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS late_delivery_rate
FROM olist_orders_dataset AS o
JOIN olist_customers_dataset AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
    AND JULIANDAY(o.order_delivered_customer_date) IS NOT NULL
    AND JULIANDAY(o.order_purchase_timestamp) IS NOT NULL
    AND JULIANDAY(o.order_estimated_delivery_date) IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC
LIMIT 10;


-- Question 7: Cancellation Rate by Region Which regions have the highest order cancellation rates?

SELECT
    c.customer_state AS region,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN o.order_status = 'canceled' THEN 1
            ELSE 0
        END
    ) AS canceled_orders,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN o.order_status = 'canceled' THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS cancellation_rate
FROM olist_orders_dataset AS o
JOIN olist_customers_dataset AS c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY cancellation_rate DESC
LIMIT 10;


-- Question 8: Monthly Revenue Growth How does revenue grow from month to month?

WITH monthly_sales AS (
    SELECT
        STRFTIME('%Y-%m',
            o.order_purchase_timestamp) AS month,
        SUM(i.price) AS revenue
    FROM olist_orders_dataset AS o
    JOIN olist_order_items_dataset AS i
        ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
        AND STRFTIME('%Y-%m',
            o.order_purchase_timestamp)
            BETWEEN '2017-01' AND '2018-08'
    GROUP BY month
),
growth AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month)
            AS previous_revenue
    FROM monthly_sales
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,
    ROUND(
        100.0 * (revenue - previous_revenue)
        / NULLIF(previous_revenue, 0), 2
    ) AS growth_rate
FROM growth
ORDER BY month;


-- Data Quality Check: Missing Values

SELECT
    COUNT(*) AS total_orders,
    SUM(CASE
        WHEN order_id IS NULL OR TRIM(order_id) = ''
        THEN 1 ELSE 0
    END) AS missing_order_id,
    SUM(CASE
        WHEN customer_id IS NULL OR TRIM(customer_id) = ''
        THEN 1 ELSE 0
    END) AS missing_customer_id,
    SUM(CASE
        WHEN order_status IS NULL OR TRIM(order_status) = ''
        THEN 1 ELSE 0
    END) AS missing_status,
    SUM(CASE
        WHEN order_delivered_customer_date IS NULL
        OR TRIM(order_delivered_customer_date) = ''
        THEN 1 ELSE 0
    END) AS missing_delivery_date
FROM olist_orders_dataset;


-- Data Quality Check: Duplicates

SELECT 'Orders' AS table_name,
COUNT(*) - COUNT(DISTINCT order_id) AS duplicates
FROM olist_orders_dataset

UNION ALL

SELECT 'Customers',
COUNT(*) - COUNT(DISTINCT customer_id)
FROM olist_customers_dataset

UNION ALL

SELECT 'Products',
COUNT(*) - COUNT(DISTINCT product_id)
FROM olist_products_dataset

UNION ALL

SELECT 'Order Items',
COUNT(*) - COUNT(DISTINCT order_id || ':' || order_item_id)
FROM olist_order_items_dataset

UNION ALL

SELECT 'Payments',
COUNT(*) - COUNT(DISTINCT order_id || ':' || payment_sequential)
FROM olist_order_payments_dataset;

-- KPI Summary

SELECT
    ROUND(SUM(i.price), 2) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(
        SUM(i.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value,
    COUNT(*) AS total_items_sold
FROM olist_orders_dataset AS o
JOIN olist_order_items_dataset AS i
    ON o.order_id = i.order_id
JOIN olist_customers_dataset AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';

