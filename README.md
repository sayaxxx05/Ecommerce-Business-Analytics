# README – E-Commerce Business Analytics

**Student:** Shakirova Saikal  
**Group:** IEMIT-23  
**Course:** Business Analytics

## 1. Project Overview

This project analyzes e-commerce business performance using SQL and the Brazilian E-Commerce Public Dataset by Olist. The main objective is to evaluate sales, customer behavior, product performance, payment methods, and delivery efficiency.

## 2. Tools and Technologies

- DB Browser for SQLite
- SQLite
- SQL
- Google Docs
- Kaggle Dataset

## 3. Dataset

The project uses the Brazilian E-Commerce Public Dataset by Olist.

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The analysis uses five related tables:

- Orders
- Customers
- Products
- Order Items
- Order Payments

## 4. Project Files

- `ecomerce.db` — SQLite database.
- `ecommerce_analysis.sqbpro` — DB Browser project.
- `SQL_Queries.sql` — SQL queries used for business analysis.
- `SQL_Report` — analytical results and key performance indicators.
- `Manager_Memo` — business findings, recommendations, and limitations.
- `README` — instructions for running the project.

## 5. How to Run SQL Queries

1. Install DB Browser for SQLite from https://sqlitebrowser.org/
2. Download the project files.
3. Open DB Browser for SQLite.
4. Click **Open Database**.
5. Select the `ecomerce.db` file.
6. Navigate to the **Execute SQL** tab.
7. Click the folder icon to open the `SQL_Queries.sql` file.
8. Select the SQL query you want to execute.
9. Click the **Execute SQL** button.
10. Review the results displayed below the SQL editor.

## 6. Business Questions

1. How do monthly sales and revenue change over time?
2. Which product categories generate the highest revenue?
3. Which regions have the highest average order value?
4. What percentage of customers make repeat purchases?
5. Which payment methods are most frequently used?
6. Which regions have the longest delivery times?
7. Which regions have the highest order cancellation rates?
8. How does revenue grow from month to month?

## 7. SQL Techniques

The project uses JOIN, GROUP BY, ORDER BY, aggregate functions, CASE WHEN, Common Table Expressions (CTEs), and the LAG window function.

Data quality checks are also included to identify missing values and duplicate records.

## 8. Expected Results

The SQL queries provide information about revenue, orders, customer retention, product performance, payment preferences, and delivery efficiency. These results support business recommendations presented in the Manager Memo.
