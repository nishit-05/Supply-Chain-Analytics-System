-- RAW DATA IMPORT SCRIPT
-- Database: supply_chain_existing
-- Purpose: Load original CSV datasets

CREATE DATABASE IF NOT EXISTS supply_chain_existing;
USE supply_chain_existing;

DROP TABLE IF EXISTS sales_test;
DROP TABLE IF EXISTS canceled_test;

CREATE TABLE sales_test (
    ORDER_NO INT,
    CUSTOMER_NO DOUBLE,
    ITEM BIGINT,
    NS_ORDER INT,
    NS_SHIP INT,
    DATE VARCHAR(50)
);

CREATE TABLE canceled_test (
    ORDER_NO INT,
    CUSTOMER_NO DOUBLE,
    ITEM BIGINT,
    NC_ORDER INT,
    NC_SHIP INT
);

-- IMPORTANT:
-- Update file paths according to your local system
-- Enable local_infile if required

LOAD DATA LOCAL INFILE 'raw_data/sales_test.csv'
INTO TABLE sales_test
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'raw_data/canceled_test.csv'
INTO TABLE canceled_test
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
