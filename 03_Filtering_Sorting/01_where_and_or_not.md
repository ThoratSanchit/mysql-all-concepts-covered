# 01. WHERE, AND, OR, NOT

## What is WHERE?
`WHERE` filters rows — only rows matching the condition are returned.

## Syntax
```sql
SELECT columns FROM table WHERE condition;
```

## Comparison Operators
| Operator | Meaning | Example |
|----------|---------|---------|
| = | Equal | WHERE city = 'NYC' |
| != or <> | Not equal | WHERE status != 'cancelled' |
| > | Greater than | WHERE price > 100 |
| < | Less than | WHERE age < 18 |
| >= | Greater or equal | WHERE salary >= 50000 |
| <= | Less or equal | WHERE stock <= 10 |

## AND — Both conditions must be true
```sql
-- Users from New York who are older than 25
SELECT * FROM users WHERE city = 'New York' AND age > 25;

-- Products that are electronics AND cost less than $500
SELECT * FROM products WHERE category = 'electronics' AND price < 500;
```

## OR — At least one condition must be true
```sql
-- Users from New York OR Chicago
SELECT * FROM users WHERE city = 'New York' OR city = 'Chicago';

-- Orders that are pending OR processing
SELECT * FROM orders WHERE status = 'pending' OR status = 'processing';
```

## NOT — Reverses the condition
```sql
-- Users NOT from New York
SELECT * FROM users WHERE NOT city = 'New York';

-- Products NOT in electronics category
SELECT * FROM products WHERE NOT category = 'electronics';
```

## Combining AND, OR, NOT
Use parentheses to control order of evaluation:
```sql
-- Electronics under $500 OR books under $50
SELECT * FROM products 
WHERE (category = 'electronics' AND price < 500)
   OR (category = 'books' AND price < 50);

-- Active users NOT from New York
SELECT * FROM users 
WHERE is_active = TRUE AND NOT city = 'New York';
```

## Real-World Examples

### Example 1: Find high-value orders
```sql
SELECT * FROM orders
WHERE total > 1000 AND status != 'cancelled';
```

### Example 2: Find employees eligible for a bonus
```sql
SELECT name, salary, department
FROM employees
WHERE salary > 50000 AND years_experience >= 3 AND is_active = TRUE;
```

### Example 3: Find products that need restocking
```sql
SELECT name, stock, category
FROM products
WHERE stock < 10 AND is_available = TRUE;
```

---
> Next: [02 - LIKE, BETWEEN, IN](./02_like_between_in.md)
