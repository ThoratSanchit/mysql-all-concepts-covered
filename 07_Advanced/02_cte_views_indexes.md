# 02. CTEs, Views, and Indexes

---

## CTE — Common Table Expression (WITH clause)

### What is a CTE?
A CTE is a temporary named result set you define at the top of a query. It makes complex queries more readable.

### Syntax
```sql
WITH cte_name AS (
    SELECT ...
)
SELECT * FROM cte_name;
```

### Example 1: Simplify a complex query
```sql
-- Without CTE (hard to read)
SELECT name, salary FROM (
    SELECT name, salary, AVG(salary) OVER () AS avg_sal FROM employees
) t WHERE salary > avg_sal;

-- With CTE (clean and readable)
WITH avg_salary AS (
    SELECT AVG(salary) AS avg_sal FROM employees
)
SELECT name, salary
FROM employees, avg_salary
WHERE salary > avg_sal;
```

### Example 2: Multiple CTEs
```sql
WITH 
high_earners AS (
    SELECT * FROM employees WHERE salary > 80000
),
engineering AS (
    SELECT * FROM high_earners WHERE department = 'Engineering'
)
SELECT name, salary FROM engineering ORDER BY salary DESC;
```

### Example 3: Recursive CTE (org chart traversal)
```sql
WITH RECURSIVE org_tree AS (
    -- Base case: top-level employees (no manager)
    SELECT id, name, manager_id, 0 AS level
    FROM employees WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: employees with managers
    SELECT e.id, e.name, e.manager_id, ot.level + 1
    FROM employees e
    INNER JOIN org_tree ot ON e.manager_id = ot.id
)
SELECT name, level FROM org_tree ORDER BY level, name;
```

---

## Views

### What is a View?
A view is a saved SQL query that acts like a virtual table. It doesn't store data — it runs the query each time you access it.

### Create a View
```sql
-- Create a view for active customers with their order count
CREATE VIEW active_customer_summary AS
SELECT 
    c.id,
    c.name,
    c.email,
    COUNT(o.id) AS order_count,
    COALESCE(SUM(o.total), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE c.is_active = TRUE
GROUP BY c.id, c.name, c.email;

-- Use the view like a table
SELECT * FROM active_customer_summary WHERE total_spent > 500;
```

### Benefits of Views
- Simplify complex queries
- Reuse logic across multiple queries
- Security: expose only certain columns to users

### Modify and Drop Views
```sql
-- Update a view
CREATE OR REPLACE VIEW active_customer_summary AS
SELECT ...;

-- Delete a view
DROP VIEW active_customer_summary;
```

---

## Indexes

### What is an Index?
An index is a data structure that speeds up data retrieval. Like a book's index — instead of reading every page, you jump directly to the right page.

### Without Index vs With Index
```sql
-- Without index: scans ALL rows (slow on large tables)
SELECT * FROM users WHERE email = 'alice@example.com';

-- With index on email: jumps directly to the row (fast)
CREATE INDEX idx_users_email ON users(email);
SELECT * FROM users WHERE email = 'alice@example.com';
```

### Types of Indexes

#### Single Column Index
```sql
CREATE INDEX idx_product_category ON products(category);
CREATE INDEX idx_order_date ON orders(order_date);
```

#### Composite Index (multiple columns)
```sql
-- Useful when you filter by both columns together
CREATE INDEX idx_emp_dept_salary ON employees(department, salary);
```

#### Unique Index
```sql
-- Enforces uniqueness AND speeds up lookups
CREATE UNIQUE INDEX idx_users_email ON users(email);
```

### When to Use Indexes
- Columns used in WHERE clauses frequently
- Columns used in JOIN conditions
- Columns used in ORDER BY
- Foreign key columns

### When NOT to Use Indexes
- Small tables (full scan is fine)
- Columns rarely used in queries
- Tables with very frequent INSERT/UPDATE (indexes slow writes)

### Drop an Index
```sql
DROP INDEX idx_users_email ON users;
```

---
> Next: [Practice Queries](./practice.sql)
