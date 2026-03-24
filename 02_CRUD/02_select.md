# 02. SELECT — Reading Data

## What is SELECT?
`SELECT` retrieves data from one or more tables. It's the most used SQL command.

## Syntax
```sql
SELECT column1, column2 FROM table_name;
SELECT * FROM table_name;   -- * means all columns
```

## Real-World Examples

### Example 1: Get all users
```sql
SELECT * FROM users;
```

### Example 2: Get only specific columns
```sql
SELECT name, email FROM users;
```

### Example 3: Use aliases to rename columns in output
```sql
SELECT 
    name        AS customer_name,
    email       AS contact_email,
    created_at  AS joined_date
FROM users;
```

### Example 4: Select with a calculated column
```sql
SELECT 
    name,
    price,
    price * 0.9 AS discounted_price   -- 10% discount
FROM products;
```

### Example 5: Select distinct values (no duplicates)
```sql
SELECT DISTINCT category FROM products;
-- Returns each category only once
```

### Example 6: Select with a condition
```sql
SELECT name, price FROM products WHERE price < 100;
```

### Example 7: Combine string columns
```sql
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM employees;
```

## SELECT with Functions
```sql
-- Count total rows
SELECT COUNT(*) FROM users;

-- Get current date
SELECT CURRENT_DATE;

-- String functions
SELECT UPPER(name), LOWER(email) FROM users;

-- Math
SELECT name, ROUND(price, 0) AS rounded_price FROM products;
```

## Order of Clauses (Important!)
```sql
SELECT   columns
FROM     table
WHERE    condition
GROUP BY column
HAVING   group_condition
ORDER BY column
LIMIT    number;
```
You must write them in this order.

---
> Next: [03 - UPDATE](./03_update.md)
