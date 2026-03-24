# 02. LIKE, BETWEEN, IN

## LIKE — Pattern Matching
Used to search for a pattern in a string column.

### Wildcards
| Wildcard | Meaning | Example |
|----------|---------|---------|
| % | Any number of characters | 'A%' → starts with A |
| _ | Exactly one character | '_at' → cat, bat, hat |

```sql
-- Names starting with 'A'
SELECT * FROM users WHERE name LIKE 'A%';

-- Names ending with 'son'
SELECT * FROM users WHERE name LIKE '%son';

-- Names containing 'ali' anywhere
SELECT * FROM users WHERE name LIKE '%ali%';

-- 5-letter names starting with 'J'
SELECT * FROM users WHERE name LIKE 'J____';

-- Case-insensitive search (use ILIKE in PostgreSQL)
SELECT * FROM products WHERE name LIKE '%phone%';
```

### Real-World: Search products by keyword
```sql
-- Find all products with "pro" in the name
SELECT * FROM products WHERE name LIKE '%Pro%';

-- Find emails from gmail
SELECT * FROM users WHERE email LIKE '%@gmail.com';
```

## BETWEEN — Range Check
Checks if a value is within a range (inclusive on both ends).

```sql
-- Products priced between $50 and $200
SELECT * FROM products WHERE price BETWEEN 50 AND 200;

-- Orders placed in January 2024
SELECT * FROM orders 
WHERE order_date BETWEEN '2024-01-01' AND '2024-01-31';

-- Employees with salary between 40000 and 80000
SELECT * FROM employees WHERE salary BETWEEN 40000 AND 80000;
```

### NOT BETWEEN
```sql
-- Products NOT in the $50-$200 range
SELECT * FROM products WHERE price NOT BETWEEN 50 AND 200;
```

## IN — Match Against a List
Checks if a value matches any value in a list. Cleaner than multiple OR conditions.

```sql
-- Users from specific cities
SELECT * FROM users WHERE city IN ('New York', 'Chicago', 'Houston');

-- Orders with specific statuses
SELECT * FROM orders WHERE status IN ('pending', 'processing', 'shipped');

-- Products in specific categories
SELECT * FROM products WHERE category IN ('electronics', 'books');
```

### NOT IN
```sql
-- Users NOT from these cities
SELECT * FROM users WHERE city NOT IN ('New York', 'Chicago');

-- Orders that are not completed or cancelled
SELECT * FROM orders WHERE status NOT IN ('delivered', 'cancelled');
```

### IN with Subquery
```sql
-- Orders from premium customers
SELECT * FROM orders
WHERE customer_id IN (SELECT id FROM customers WHERE tier = 'premium');
```

## Combining All Three
```sql
-- Find electronics or books, priced between $20-$100, 
-- with "pro" or "plus" in the name
SELECT * FROM products
WHERE category IN ('electronics', 'books')
  AND price BETWEEN 20 AND 100
  AND name LIKE '%Pro%' OR name LIKE '%Plus%';
```

---
> Next: [03 - ORDER BY and LIMIT](./03_order_by_limit.md)
