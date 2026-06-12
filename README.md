# Supply Chain Analytics System (MySQL)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Analytics-blue)

## Introduction

This project is an end-to-end **Supply Chain Analytics System** built using **MySQL**, focused on transforming raw transactional data into **structured, decision-ready insights**.

The primary goal of this project is to demonstrate how a flat, CSV-based dataset can be redesigned into a **normalized relational database** and extended into a **KPI-driven analytics framework** that reflects how real supply chain analysis is performed in industry.

The system enables analysis of:
- Order fulfillment performance
- Backorders and partial shipments
- Inventory efficiency and availability
- Product- and customer-level demand patterns

Rather than performing isolated SQL queries on raw files, this project emphasizes **data modeling, transformation, and analytical thinking**.

---

## Project Purpose

The purpose of this project is to:

- Design a **clean and scalable data model** for supply chain analytics
- Convert raw transactional data into **structured relational tables**
- Build **reusable analytical and KPI queries**
- Simulate how supply chain performance is measured in real businesses

This project is intentionally focused on **analytics and system design**, not UI or dashboards.

---

## Dataset Usage

- **Source:** Publicly available open supply chain dataset  
- **Format:** CSV files  

The dataset is used **only as raw input**.

All subsequent work — including:
- database schema design,
- data transformation logic,
- query architecture,
- and KPI computation  

was implemented independently as part of this project.

---

## What Was Done in This Project

### 1. Database Redesign
The original flat structure was redesigned into a **normalized relational schema**, separating core entities such as:

- Products  
- Customers  
- Orders  
- Order line items  
- Inventory snapshots  

This enables accurate joins, reduced redundancy, and scalable analysis.

---

### 2. Data Transformation
A full SQL-based transformation pipeline was implemented to:

- Deduplicate products and customers
- Aggregate transactional rows into order-level records
- Normalize order line items
- Derive inventory snapshots from fulfillment data
- Apply business logic during transformation

Raw data is never analyzed directly.

---

### 3. Query Re-Architecture
All business questions that could be answered in the original flat structure were **rewritten** to work on the new schema using proper joins and aggregations.

Queries are separated into:
- **Descriptive analysis** (operational questions)
- **KPI analysis** (performance measurement)

---

### 4. KPI Framework
A business-relevant KPI framework was built to evaluate supply chain performance, including:

- Order Fulfillment Rate  
- Backorder Rate  
- Average Order Fill Rate  
- Partial Fulfillment Rate  
- Inventory Turnover  
- Stock Availability Rate  
- Stockout Frequency  
- Days of Inventory on Hand (DOH)  
- Product-level Fulfillment Performance  

These KPIs reflect metrics commonly used in real supply chain and operations analytics.

---


## Project Structure

```
Supply-Chain-Analytics-System/
│
├── raw_data/
│   ├── sales_test.csv
│   └── canceled_test.csv
│
├── schema/
│   └── schema.sql
│
├── data_transformation/
│   ├── import_raw_data.sql
│   └── transform_data.sql
│
├── analytics_queries/
│   ├── descriptive_queries.sql
│   └── kpi_queries.sql
│
└── README.md
```

---

## How to Run the Project

To reproduce the project from scratch:

1. Import the raw CSV files using `import_raw_data.sql`
2. Create the analytics schema using `schema.sql`
3. Transform and populate the analytics tables using `transform_data.sql`
4. Run descriptive queries as needed
5. Run KPI queries to analyze supply chain performance

---

## Key Takeaways

- Raw datasets were used only as input  
- The original flat structure was fully redesigned  
- All schema design, transformation logic, queries, and KPIs were implemented from scratch  
- The project represents a **complete analytics system**, not a query-only exercise  

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## Author

**Nishit Dongre**  
B.Tech in Electrical and Computer Engineering

[LinkedIn](https://www.linkedin.com/in/nishitdongre/) • [Email](mailto:nishitdongre@gmail.com)
