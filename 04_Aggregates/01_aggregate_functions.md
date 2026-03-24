# 01. Aggregate Functions — COUNT, SUM, AVG, MIN, MAX

## What are Aggregate Functions?
Aggregate functions perform a calculation on a set of rows and return a single value.

Think of them as summary functions — they answer questions like:
- "How many orders do we have?"
- "What's the total revenue?"
- "What's the average salary?"

## COUNT — Count Rows

```sql
-- Count all rows
SELECT COUNT(*) FROM orders;

-- Count non-null values in a column
SELECT COUNT(email) FROM users;   -- skips NULLs

-- Count distinct values
SELECT COUNT(DISTINCT city) FROM users;
```

Real-world:
```sql
-- How many products do we sell?
SELECT COUNT(*) AS total_products FROM products;

-- How many unique customers placed orders?
SELECT COUNT(DISTINCT customer_id) AS unique_customers FROM orders;
```

## SUM — Total of Values

```sql
-- Total revenue from all orders
SELECT SUM(total) AS total_revenue FROM orders;

-- Total stock across all products
SELECT SUM(stock) AS total_stock FROM products;
```

Real-world:
```sql
-- Total sales for January 2024
SELECT SUM(total) AS jan_revenue
FROM orders
WHERE order_date BETWEEN '2024-01-01' AND '2024-01-31';
```

## AVG — Average Value

```sql
-- Average product price
SELECT AVG(price) AS avg_price FROM products;

-- Average order value
SELECT ROUND(AVG(total), 2) AS avg_order_value FROM orders;
```

Real-world:
```sql
-- Average salary by department
SELECT department, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY department;
```

## MIN and MAX — Smallest and Largest

```sql
-- Cheapest and most expensive product
SELECT MIN(price) AS cheapest, MAX(price) AS most_expensive FROM products;

-- Earliest and latest order date
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order FROM orders;

-- Lowest and highest salary
SELECT MIN(salary) AS min_salary, MAX(salary) AS max_salary FROM employees;
```

## Combining Multiple Aggregates

```sql
-- Full sales summary
SELECT 
    COUNT(*)            AS total_orders,
    SUM(total)          AS total_revenue,
    ROUND(AVG(total),2) AS avg_order_value,
    MIN(total)          AS smallest_order,
    MAX(total)          AS largest_order
FROM orders
WHERE status = 'delivered';
```

---
> Next: [02 - GROUP BY and HAVING](./02_group_by_having.md)
