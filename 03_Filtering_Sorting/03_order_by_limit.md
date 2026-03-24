# 03. ORDER BY and LIMIT / TOP

## ORDER BY — Sorting Results
Sorts the result set by one or more columns.

### Syntax
```sql
SELECT columns FROM table ORDER BY column ASC;   -- ascending (default)
SELECT columns FROM table ORDER BY column DESC;  -- descending
```

### Examples

```sql
-- Products sorted by price (cheapest first)
SELECT name, price FROM products ORDER BY price ASC;

-- Products sorted by price (most expensive first)
SELECT name, price FROM products ORDER BY price DESC;

-- Users sorted alphabetically by name
SELECT * FROM users ORDER BY name ASC;

-- Orders sorted by date (newest first)
SELECT * FROM orders ORDER BY order_date DESC;
```

### Sort by Multiple Columns
```sql
-- Sort by category first, then by price within each category
SELECT name, category, price 
FROM products 
ORDER BY category ASC, price DESC;

-- Sort employees by department, then by salary (highest first)
SELECT name, department, salary
FROM employees
ORDER BY department ASC, salary DESC;
```

### Sort by Column Position (not recommended but valid)
```sql
SELECT name, price, category FROM products ORDER BY 2 DESC;
-- 2 refers to the second column (price)
```

## LIMIT — Restrict Number of Rows

### MySQL / PostgreSQL / SQLite
```sql
-- Get only the first 5 products
SELECT * FROM products LIMIT 5;

-- Get 10 products, skip the first 20 (pagination)
SELECT * FROM products LIMIT 10 OFFSET 20;
```

### SQL Server / MS Access
```sql
-- SQL Server uses TOP
SELECT TOP 5 * FROM products;
SELECT TOP 10 * FROM products ORDER BY price DESC;
```

### Oracle
```sql
-- Oracle uses ROWNUM or FETCH
SELECT * FROM products WHERE ROWNUM <= 5;
-- Modern Oracle:
SELECT * FROM products FETCH FIRST 5 ROWS ONLY;
```

## Real-World Examples

### Example 1: Top 5 most expensive products
```sql
SELECT name, price 
FROM products 
ORDER BY price DESC 
LIMIT 5;
```

### Example 2: Most recent 10 orders
```sql
SELECT id, user_id, total, order_date
FROM orders
ORDER BY order_date DESC
LIMIT 10;
```

### Example 3: Pagination (page 3, 10 items per page)
```sql
-- Page 1: OFFSET 0,  Page 2: OFFSET 10, Page 3: OFFSET 20
SELECT * FROM products
ORDER BY id
LIMIT 10 OFFSET 20;
```

### Example 4: Bottom 3 lowest-rated products
```sql
SELECT name, avg_rating
FROM products
ORDER BY avg_rating ASC
LIMIT 3;
```

### Example 5: Latest registered user
```sql
SELECT * FROM users ORDER BY created_at DESC LIMIT 1;
```

---
> Next: [Practice Queries](./practice.sql)
