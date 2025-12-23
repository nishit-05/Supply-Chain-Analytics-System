-- DATA TRANSFORMATION SCRIPT
-- From: supply_chain_existing
-- To:   supply_chain_analytics

USE supply_chain_analytics;

-- ---------- PRODUCTS ----------
INSERT INTO products (product_id, product_name, category, reorder_level, unit_cost)
SELECT DISTINCT
    ITEM,
    CONCAT('Product-', ITEM),
    'General',
    50,
    10.00
FROM supply_chain_existing.sales_test;


-- ---------- CUSTOMERS ----------
INSERT INTO customers (customer_id, customer_name, customer_region)
SELECT DISTINCT
    CUSTOMER_NO,
    CONCAT('Customer-', CUSTOMER_NO),
    'Unknown'
FROM supply_chain_existing.sales_test;


-- ---------- ORDERS ----------
INSERT INTO orders (
    order_id,
    customer_id,
    order_date,
    expected_delivery_date,
    actual_delivery_date,
    order_status
)
SELECT
    s.ORDER_NO,
    s.CUSTOMER_NO,
    STR_TO_DATE(s.DATE, '%W, %M %e, %Y'),
    DATE_ADD(STR_TO_DATE(s.DATE, '%W, %M %e, %Y'), INTERVAL 5 DAY),
    DATE_ADD(STR_TO_DATE(s.DATE, '%W, %M %e, %Y'), INTERVAL 3 DAY),
    CASE
        WHEN c.ORDER_NO IS NOT NULL THEN 'Cancelled'
        ELSE 'Delivered'
    END
FROM supply_chain_existing.sales_test s
LEFT JOIN supply_chain_existing.canceled_test c
ON s.ORDER_NO = c.ORDER_NO
GROUP BY s.ORDER_NO, s.CUSTOMER_NO, s.DATE;


-- ---------- ORDER ITEMS ----------
INSERT INTO order_items (
    order_id,
    product_id,
    ordered_quantity,
    shipped_quantity
)
SELECT
    ORDER_NO,
    ITEM,
    NS_ORDER,
    NS_SHIP
FROM supply_chain_existing.sales_test;


-- ---------- INVENTORY SNAPSHOTS ----------
INSERT INTO inventory_snapshots (product_id, snapshot_date, on_hand_quantity)
SELECT
    oi.product_id,
    o.order_date,
    500 - SUM(oi.shipped_quantity)
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY oi.product_id, o.order_date;
