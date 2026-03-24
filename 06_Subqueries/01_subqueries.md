# 01. Subqueries

## What is a Subquery?
A subquery is a query nested inside another query. The inner query runs first, and its result is used by the outer query.

```sql
SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);
--             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
--             This is the subquery (inner query)
```

## Types of Subqueries

---

## 1. Single-Row Subquery
Returns exactly one row and one column. Used with `=`, `>`, `<`, etc.

```sql
-- Find employees earning more than the average salary
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Find the most expensive product
SELECT name, price
FROM products
WHERE price = (SELECT MAX(price) FROM products);

-- Find the customer who placed the largest order
SELECT name FROM customers
WHERE id = (SELECT customer_id FROM orders ORDER BY total DESC LIMIT 1);
```

---

## 2. Multi-Row Subquery
Returns multiple rows. Used with `IN`, `NOT IN`, `ANY`, `ALL`.

### With IN
```sql
-- Find customers who have placed at least one order
SELECT name FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM orders);

-- Find products that have been ordered
SELECT name, price FROM products
WHERE id IN (SELECT DISTINCT product_id FROM orders);

-- Find employees in departments with avg salary > 70000
SELECT name, department FROM employees
WHERE department IN (
    SELECT department FROM employees
    GROUP BY department
    HAVING AVG(salary) > 70000
);
```

### With NOT IN
```sql
-- Find customers who have NEVER ordered
SELECT name FROM customers
WHERE id NOT IN (SELECT DISTINCT customer_id FROM orders WHERE customer_id IS NOT NULL);

-- Find products never ordered
SELECT name FROM products
WHERE id NOT IN (SELECT DISTINCT product_id FROM orders);
```

### With ANY / ALL
```sql
-- Employees earning more than ANY employee in HR
SELECT name, salary FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE department = 'HR');

-- Employees earning more than ALL employees in HR
SELECT name, salary FROM employees
WHERE salary > ALL (SELECT salary FROM employees WHERE department = 'HR');
```

---

## 3. Correlated Subquery
The inner query references a column from the outer query. It runs once for each row of the outer query.

```sql
-- Find employees earning more than the average salary in THEIR department
SELECT name, department, salary
FROM employees e1
WHERE salary > (
    SELECT AVG(salary)
    FROM employees e2
    WHERE e2.department = e1.department   -- references outer query
);

-- Find customers whose total spending is above average
SELECT name FROM customers c
WHERE (
    SELECT SUM(total) FROM orders o WHERE o.customer_id = c.id
) > (SELECT AVG(total) FROM orders);
```

---

## Subquery in FROM (Derived Table)
```sql
-- Use a subquery as a temporary table
SELECT dept_summary.department, dept_summary.avg_salary
FROM (
    SELECT department, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department
) AS dept_summary
WHERE dept_summary.avg_salary > 60000;
```

---

## Subquery vs JOIN — When to Use Which?
| Situation | Use |
|-----------|-----|
| Simple existence check | Subquery with IN/EXISTS |
| Need columns from both tables | JOIN |
| Correlated logic (per-row) | Correlated subquery |
| Performance critical | JOIN (usually faster) |

---
> Next: [Practice Queries](./practice.sql)
