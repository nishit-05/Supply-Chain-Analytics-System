CREATE DATABASE IF NOT EXISTS supply_chain_analytics;
USE supply_chain_analytics;

CREATE TABLE products (
    product_id BIGINT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    reorder_level INT,
    unit_cost DECIMAL(10,2)
);

CREATE TABLE customers (
    customer_id DOUBLE PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_region VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id DOUBLE,
    order_date DATE,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    order_status VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id BIGINT,
    ordered_quantity INT,
    shipped_quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE inventory_snapshots (
    snapshot_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT,
    snapshot_date DATE,
    on_hand_quantity INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
