# 02. GROUP BY and HAVING

## GROUP BY — Group Rows Together
`GROUP BY` groups rows that have the same value in a column, so you can apply aggregate functions to each group.

### Syntax
```sql
SELECT column, AGGREGATE(other_column)
FROM table
GROUP BY column;
```

### Real-World Examples

#### Example 1: Count orders per customer
```sql
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id;
```

#### Example 2: Total revenue per product category
```sql
SELECT category, SUM(price * stock) AS inventory_value
FROM products
GROUP BY category;
```

#### Example 3: Average salary per department
```sql
SELECT department, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY department
ORDER BY avg_salary DESC;
```

#### Example 4: Number of users per city
```sql
SELECT city, COUNT(*) AS user_count
FROM users
GROUP BY city
ORDER BY user_count DESC;
```

#### Example 5: Group by multiple columns
```sql
-- Sales per category per month
SELECT 
    category,
    MONTH(order_date) AS month,
    SUM(total) AS monthly_revenue
FROM orders
JOIN products ON orders.product_id = products.id
GROUP BY category, MONTH(order_date);
```

## HAVING — Filter Groups
`WHERE` filters individual rows. `HAVING` filters groups (after GROUP BY).

### Key Difference
```sql
-- WHERE filters BEFORE grouping
SELECT department, AVG(salary)
FROM employees
WHERE is_active = TRUE          -- filter rows first
GROUP BY department;

-- HAVING filters AFTER grouping
SELECT department, AVG(salary) AS avg_sal
FROM employees
GROUP BY department
HAVING avg_sal > 70000;         -- filter groups after aggregation
```

### Real-World Examples

#### Example 1: Departments with more than 5 employees
```sql
SELECT department, COUNT(*) AS emp_count
FROM employees
GROUP BY department
HAVING emp_count > 5;
```

#### Example 2: Customers who placed more than 3 orders
```sql
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING order_count > 3;
```

#### Example 3: Categories with average price over $100
```sql
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category
HAVING avg_price > 100;
```

#### Example 4: WHERE + GROUP BY + HAVING together
```sql
-- Active employees, grouped by department,
-- show only departments where avg salary > 60000
SELECT 
    department,
    COUNT(*) AS headcount,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE is_active = TRUE              -- filter rows
GROUP BY department                 -- group
HAVING avg_salary > 60000           -- filter groups
ORDER BY avg_salary DESC;           -- sort
```

---
> Next: [Practice Queries](./practice.sql)
