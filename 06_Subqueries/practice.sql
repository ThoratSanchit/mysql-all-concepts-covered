-- ============================================================
-- 06_Subqueries — Practice Queries
-- Topics: Single-row, Multi-row, Correlated Subqueries
-- ============================================================

-- (Reuse tables from previous sections or recreate below)

-- ------------------------------------------------------------
-- EASY — Single-row subqueries
-- ------------------------------------------------------------

-- Q1: Find products priced above the average price
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Q2: Find the most expensive product
SELECT name, price
FROM products
WHERE price = (SELECT MAX(price) FROM products);

-- Q3: Find employees earning more than the company average salary
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Q4: Find the most recent order
SELECT * FROM orders
WHERE order_date = (SELECT MAX(order_date) FROM orders);

-- ------------------------------------------------------------
-- MEDIUM — Multi-row subqueries
-- ------------------------------------------------------------

-- Q5: Find customers who have placed at least one order
SELECT name, city
FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM orders);

-- Q6: Find customers who have NEVER placed an order
SELECT name, city
FROM customers
WHERE id NOT IN (
    SELECT DISTINCT customer_id FROM orders WHERE customer_id IS NOT NULL
);

-- Q7: Find products that have been ordered at least once
SELECT name, price, category
FROM products
WHERE id IN (SELECT DISTINCT product_id FROM orders);

-- Q8: Find employees in departments where average salary > 70000
SELECT name, department, salary
FROM employees
WHERE department IN (
    SELECT department
    FROM employees
    GROUP BY department
    HAVING AVG(salary) > 70000
);

-- Q9: Find orders with total greater than ANY single product price
SELECT id, total FROM orders
WHERE total > ANY (SELECT price FROM products);

-- Q10: Find orders with total greater than ALL product prices
SELECT id, total FROM orders
WHERE total > ALL (SELECT price FROM products);

-- ------------------------------------------------------------
-- HARD — Correlated subqueries
-- ------------------------------------------------------------

-- Q11: Find employees earning more than the average in their own department
SELECT name, department, salary
FROM employees e1
WHERE salary > (
    SELECT AVG(salary)
    FROM employees e2
    WHERE e2.department = e1.department
)
ORDER BY department, salary DESC;

-- Q12: Find customers whose total spending is above the overall average order total
SELECT c.name, c.city
FROM customers c
WHERE (
    SELECT COALESCE(SUM(o.total), 0)
    FROM orders o
    WHERE o.customer_id = c.id
) > (SELECT AVG(total) FROM orders);

-- Q13: For each product, show how many times it was ordered
SELECT 
    p.name,
    p.price,
    (SELECT COUNT(*) FROM orders o WHERE o.product_id = p.id) AS times_ordered
FROM products p
ORDER BY times_ordered DESC;

-- Q14: Find the second highest salary
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q15: Subquery in FROM — departments with above-average headcount
SELECT department, emp_count
FROM (
    SELECT department, COUNT(*) AS emp_count
    FROM employees
    GROUP BY department
) AS dept_counts
WHERE emp_count > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(*) AS cnt FROM employees GROUP BY department
    ) AS avg_counts
);
