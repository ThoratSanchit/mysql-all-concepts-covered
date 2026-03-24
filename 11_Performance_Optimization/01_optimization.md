# 01. Performance Optimization

## Why Does Query Performance Matter?
A slow query on a table with 100 rows is fine. The same query on a table with 10 million rows can take minutes. Performance optimization is about making queries fast at scale.

---

## 1. Indexing for Performance

### How Indexes Work
Without an index, the database scans every row (full table scan). With an index, it jumps directly to matching rows.

```sql
-- Slow: full table scan on 10M rows
SELECT * FROM users WHERE email = 'alice@example.com';

-- Create index
CREATE INDEX idx_users_email ON users(email);

-- Now fast: index lookup
SELECT * FROM users WHERE email = 'alice@example.com';
```

### When to Add Indexes
- Columns in WHERE clauses
- Columns in JOIN conditions
- Columns in ORDER BY
- Foreign key columns

### Composite Index — Column Order Matters
```sql
-- This index helps queries that filter by (department) or (department + salary)
CREATE INDEX idx_emp_dept_salary ON employees(department, salary);

-- Uses index ✅
SELECT * FROM employees WHERE department = 'Engineering';
SELECT * FROM employees WHERE department = 'Engineering' AND salary > 80000;

-- Does NOT use index ❌ (leading column missing)
SELECT * FROM employees WHERE salary > 80000;
```

---

## 2. Query Optimization Tips

### Tip 1: SELECT only what you need
```sql
-- ❌ Slow: fetches all columns
SELECT * FROM orders WHERE status = 'pending';

-- ✅ Fast: fetches only needed columns
SELECT id, customer_id, total FROM orders WHERE status = 'pending';
```

### Tip 2: Avoid functions on indexed columns in WHERE
```sql
-- ❌ Index on order_date is NOT used (function wraps the column)
SELECT * FROM orders WHERE YEAR(order_date) = 2024;

-- ✅ Index IS used (range condition on the column directly)
SELECT * FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31';
```

### Tip 3: Avoid leading wildcards in LIKE
```sql
-- ❌ Can't use index (starts with wildcard)
SELECT * FROM products WHERE name LIKE '%phone%';

-- ✅ Can use index (wildcard only at end)
SELECT * FROM products WHERE name LIKE 'phone%';
```

### Tip 4: Use EXISTS instead of IN for large subqueries
```sql
-- ❌ Slower for large datasets
SELECT * FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE total > 1000);

-- ✅ Faster: stops at first match
SELECT * FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.id AND o.total > 1000
);
```

### Tip 5: Avoid SELECT DISTINCT when not needed
```sql
-- ❌ DISTINCT forces a sort/dedup operation
SELECT DISTINCT customer_id FROM orders;

-- ✅ If you just need existence, use EXISTS or GROUP BY
SELECT customer_id FROM orders GROUP BY customer_id;
```

### Tip 6: Use LIMIT for large result sets
```sql
-- ❌ Returns all 1M rows
SELECT * FROM logs ORDER BY created_at DESC;

-- ✅ Returns only what you need
SELECT * FROM logs ORDER BY created_at DESC LIMIT 100;
```

---

## 3. EXPLAIN — Execution Plans

`EXPLAIN` shows how MySQL will execute a query — which indexes it uses, how many rows it scans, etc.

```sql
EXPLAIN SELECT * FROM orders WHERE customer_id = 5;
```

### Key Columns in EXPLAIN Output
| Column | What to Look For |
|--------|-----------------|
| type | `const` or `ref` = good, `ALL` = full scan (bad) |
| key | Which index is being used |
| rows | Estimated rows scanned (lower = better) |
| Extra | `Using index` = good, `Using filesort` = may be slow |

### Example
```sql
-- Before index
EXPLAIN SELECT * FROM users WHERE email = 'alice@example.com';
-- type: ALL, rows: 100000 (bad!)

CREATE INDEX idx_email ON users(email);

-- After index
EXPLAIN SELECT * FROM users WHERE email = 'alice@example.com';
-- type: ref, rows: 1 (great!)
```

---

## 4. Common Performance Anti-Patterns

| Anti-Pattern | Problem | Fix |
|-------------|---------|-----|
| SELECT * | Fetches unnecessary data | Select only needed columns |
| No indexes on FK columns | Slow JOINs | Add indexes on foreign keys |
| N+1 queries | 1 query per row in a loop | Use JOIN instead |
| Functions in WHERE | Bypasses indexes | Rewrite condition |
| Missing LIMIT | Returns too many rows | Add LIMIT |

---
> Next: [Practice Queries](./practice.sql)
