-- DESCRIPTIVE SUPPLY CHAIN ANALYSIS
-- Compatible with supply_chain_analytics


USE supply_chain_analytics;

-- BASIC ANALYSIS 

-- 1. Orders placed in January 2017
SELECT COUNT(*) AS orders_placed_in_january
FROM orders
WHERE order_date BETWEEN '2017-01-01' AND '2017-01-31';


-- 2. Total units ordered in February 2017
SELECT SUM(oi.ordered_quantity) AS total_units_ordered_february
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_date BETWEEN '2017-02-01' AND '2017-02-28';


-- 3. Number of cancelled orders per customer
SELECT
    c.customer_id,
    COUNT(o.order_id) AS cancelled_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'Cancelled'
GROUP BY c.customer_id;


-- 4. Number of unique customers
SELECT COUNT(*) AS unique_customers
FROM customers;


-- 5. Average number of items ordered per order
SELECT
    ROUND(AVG(order_total), 2) AS avg_items_per_order
FROM (
    SELECT
        order_id,
        SUM(ordered_quantity) AS order_total
    FROM order_items
    GROUP BY order_id
) t;


-- 6. Top 5 most ordered products
SELECT
    p.product_id,
    SUM(oi.ordered_quantity) AS total_ordered
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id
ORDER BY total_ordered DESC
LIMIT 5;


-- 7. Successful orders for specific customers in January 2017
SELECT
    o.customer_id,
    SUM(oi.shipped_quantity) AS total_successful_units
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.customer_id IN (1857566, 1358538)
  AND o.order_date BETWEEN '2017-01-01' AND '2017-01-31'
  AND o.order_status = 'Delivered'
GROUP BY o.customer_id;


-- INTERMEDIATE ANALYSIS

-- 8. Ordered vs Cancelled units per product
SELECT
    p.product_id,
    SUM(oi.ordered_quantity) AS total_ordered,
    SUM(
        CASE WHEN o.order_status = 'Cancelled'
             THEN oi.ordered_quantity ELSE 0 END
    ) AS total_cancelled
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id;


-- 9. Successful vs cancelled units per product
SELECT
    p.product_id,
    SUM(oi.shipped_quantity) AS successful_units,
    SUM(
        CASE WHEN o.order_status = 'Cancelled'
             THEN oi.ordered_quantity ELSE 0 END
    ) AS cancelled_units
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id;


-- 10. Order size classification (High / Medium / Low)
SELECT
    oi.order_id,
    oi.ordered_quantity,
    CASE
        WHEN oi.ordered_quantity > 50 THEN 'High'
        WHEN oi.ordered_quantity BETWEEN 20 AND 50 THEN 'Medium'
        ELSE 'Low'
    END AS order_size_category
FROM order_items oi;


-- 11. Shipment percentage per customer
SELECT
    o.customer_id,
    ROUND(
        SUM(oi.shipped_quantity) / SUM(oi.ordered_quantity) * 100,
        2
    ) AS shipment_percentage
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.customer_id;


-- 12. Top 3 customers with most cancelled orders
SELECT
    customer_id,
    COUNT(order_id) AS cancelled_orders
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY customer_id
ORDER BY cancelled_orders DESC
LIMIT 3;


-- 13. Products cancelled more than shipped
SELECT
    p.product_id,
    SUM(oi.ordered_quantity) AS cancelled_units,
    SUM(oi.shipped_quantity) AS shipped_units
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Cancelled'
GROUP BY p.product_id
HAVING cancelled_units > shipped_units;


-- 14. Customer with most orders in January 2017
SELECT
    customer_id,
    COUNT(order_id) AS order_count
FROM orders
WHERE order_date BETWEEN '2017-01-01' AND '2017-01-31'
GROUP BY customer_id
ORDER BY order_count DESC
LIMIT 1;


-- ADVANCED ANALYTICS

-- 15. Cumulative ordered quantity per customer over time
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    SUM(oi.ordered_quantity) AS order_units,
    SUM(SUM(oi.ordered_quantity))
        OVER (PARTITION BY o.customer_id ORDER BY o.order_date)
        AS cumulative_units,
    ROW_NUMBER()
        OVER (PARTITION BY o.customer_id ORDER BY o.order_date)
        AS order_rank
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.customer_id, o.order_date;


-- 16. Top 3 customers by cancellations and their total ordered units
WITH cancelled_customers AS (
    SELECT customer_id, COUNT(*) AS cancelled_orders
    FROM orders
    WHERE order_status = 'Cancelled'
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.cancelled_orders,
    COALESCE(SUM(oi.ordered_quantity), 0) AS total_units_ordered
FROM cancelled_customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.cancelledled_orders
ORDER BY cancelled_orders DESC
LIMIT 3;


-- 17. Contribution of top 5 customers to total demand
WITH total_demand AS (
    SELECT SUM(ordered_quantity) AS total_units
    FROM order_items
),
top_customers AS (
    SELECT
        o.customer_id,
        SUM(oi.ordered_quantity) AS customer_units
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
    ORDER BY customer_units DESC
    LIMIT 5
)
SELECT
    customer_id,
    ROUND(customer_units / (SELECT total_units FROM total_demand) * 100, 2)
    AS contribution_percent
FROM top_customers;


-- 18. ABC classification of products
WITH product_sales AS (
    SELECT
        product_id,
        SUM(ordered_quantity) AS total_units
    FROM order_items
    GROUP BY product_id
),
ranked_products AS (
    SELECT
        product_id,
        total_units,
        NTILE(100) OVER (ORDER BY total_units DESC) AS percentile
    FROM product_sales
)
SELECT
    product_id,
    CASE
        WHEN percentile <= 20 THEN 'A'
        WHEN percentile <= 50 THEN 'B'
        ELSE 'C'
    END AS abc_class
FROM ranked_products;


-- EXTRA HIGH-VALUE QUERIES (NEW)

-- 19. Average fulfillment ratio per product
SELECT
    product_id,
    ROUND(SUM(shipped_quantity) / SUM(ordered_quantity) * 100, 2)
    AS fulfillment_percent
FROM order_items
GROUP BY product_id;


-- 20. Partial fulfillment rate
SELECT
    ROUND(
        SUM(CASE WHEN shipped_quantity < ordered_quantity THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS partial_fulfillment_rate
FROM order_items;


-- 21. Stockout frequency per product
SELECT
    product_id,
    COUNT(*) AS stockout_days
FROM inventory_snapshots
WHERE on_hand_quantity <= 0
GROUP BY product_id
ORDER BY stockout_days DESC;


-- 22. Average days inventory stayed available
SELECT
    product_id,
    ROUND(AVG(CASE WHEN on_hand_quantity > 0 THEN 1 ELSE 0 END) * 100, 2)
    AS availability_percent
FROM inventory_snapshots
GROUP BY product_id;
