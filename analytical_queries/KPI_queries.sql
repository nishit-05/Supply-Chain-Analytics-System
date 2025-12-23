-- SUPPLY CHAIN KPI QUERIES
-- Database: supply_chain_analytics
-- Purpose: Measure performance, reliability, and efficiency


USE supply_chain_analytics;

-- KPI 1: ORDER FULFILLMENT RATE
-- % of orders that were completely shipped

WITH order_totals AS (
    SELECT
        order_id,
        SUM(ordered_quantity) AS total_ordered,
        SUM(shipped_quantity) AS total_shipped
    FROM order_items
    GROUP BY order_id
),
order_fulfillment AS (
    SELECT
        order_id,
        CASE
            WHEN total_shipped = total_ordered THEN 1
            ELSE 0
        END AS is_fulfilled
    FROM order_totals
)
SELECT
    ROUND(AVG(is_fulfilled) * 100, 2) AS order_fulfillment_rate_percent
FROM order_fulfillment;


-- KPI 2: BACKORDER RATE
-- % of order items where shipped < ordered

WITH item_backorders AS (
    SELECT
        CASE
            WHEN shipped_quantity < ordered_quantity THEN 1
            ELSE 0
        END AS is_backordered
    FROM order_items
)
SELECT
    ROUND(AVG(is_backordered) * 100, 2) AS backorder_rate_percent
FROM item_backorders;


-- KPI 3: INVENTORY TURNOVER
-- How fast inventory is consumed

WITH total_shipped AS (
    SELECT SUM(shipped_quantity) AS total_units_shipped
    FROM order_items
),
average_inventory AS (
    SELECT AVG(on_hand_quantity) AS avg_inventory_units
    FROM inventory_snapshots
)
SELECT
    ROUND(total_units_shipped / avg_inventory_units, 2) AS inventory_turnover
FROM total_shipped, average_inventory;


-- KPI 4: STOCK AVAILABILITY RATE
-- % of time inventory was available (>0)

WITH stock_status AS (
    SELECT
        CASE
            WHEN on_hand_quantity > 0 THEN 1
            ELSE 0
        END AS is_available
    FROM inventory_snapshots
)
SELECT
    ROUND(AVG(is_available) * 100, 2) AS stock_availability_rate_percent
FROM stock_status;



-- KPI 5: AVERAGE ORDER FILL RATE
-- Avg shipped / ordered ratio per order

WITH order_fill AS (
    SELECT
        order_id,
        SUM(shipped_quantity) / SUM(ordered_quantity) AS fill_ratio
    FROM order_items
    GROUP BY order_id
)
SELECT
    ROUND(AVG(fill_ratio) * 100, 2) AS avg_order_fill_rate_percent
FROM order_fill;


-- KPI 6: PARTIAL FULFILLMENT RATE
-- % of orders that were partially fulfilled

WITH order_status_calc AS (
    SELECT
        order_id,
        CASE
            WHEN SUM(shipped_quantity) = SUM(ordered_quantity) THEN 'Full'
            WHEN SUM(shipped_quantity) = 0 THEN 'None'
            ELSE 'Partial'
        END AS fulfillment_status
    FROM order_items
    GROUP BY order_id
)
SELECT
    ROUND(
        SUM(CASE WHEN fulfillment_status = 'Partial' THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS partial_fulfillment_rate_percent
FROM order_status_calc;



-- KPI 7: AVERAGE ORDER SIZE
-- Avg number of units per order

WITH order_size AS (
    SELECT
        order_id,
        SUM(ordered_quantity) AS total_units
    FROM order_items
    GROUP BY order_id
)
SELECT
    ROUND(AVG(total_units), 2) AS avg_units_per_order
FROM order_size;



-- KPI 8: PRODUCT-LEVEL FULFILLMENT RATE
-- Identifies weak-performing products

SELECT
    product_id,
    ROUND(SUM(shipped_quantity) / SUM(ordered_quantity) * 100, 2)
        AS product_fulfillment_rate_percent
FROM order_items
GROUP BY product_id
ORDER BY product_fulfillment_rate_percent ASC;



-- KPI 9: STOCKOUT FREQUENCY
-- Number of days inventory was <= 0

SELECT
    product_id,
    COUNT(*) AS stockout_days
FROM inventory_snapshots
WHERE on_hand_quantity <= 0
GROUP BY product_id
ORDER BY stockout_days DESC;



-- KPI 10: DAYS OF INVENTORY ON HAND (DOH)
-- How long inventory would last at current demand rate

WITH daily_demand AS (
    SELECT
        oi.product_id,
        SUM(oi.shipped_quantity) / COUNT(DISTINCT o.order_date)
            AS avg_daily_demand
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    GROUP BY oi.product_id
),
current_inventory AS (
    SELECT
        product_id,
        AVG(on_hand_quantity) AS avg_inventory
    FROM inventory_snapshots
    GROUP BY product_id
)
SELECT
    d.product_id,
    ROUND(c.avg_inventory / d.avg_daily_demand, 2)
        AS days_of_inventory_on_hand
FROM daily_demand d
JOIN current_inventory c
ON d.product_id = c.product_id
ORDER BY days_of_inventory_on_hand ASC;
