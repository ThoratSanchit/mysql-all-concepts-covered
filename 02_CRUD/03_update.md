# 03. UPDATE — Modifying Data

## What is UPDATE?
`UPDATE` changes existing data in a table. Always use `WHERE` — without it, you update EVERY row.

## Syntax
```sql
UPDATE table_name
SET column1 = value1, column2 = value2
WHERE condition;
```

## ⚠️ Golden Rule
**Always use WHERE with UPDATE.** Without it, every row gets updated.

```sql
-- ❌ DANGEROUS — updates ALL users
UPDATE users SET is_active = FALSE;

-- ✅ SAFE — updates only user with id = 5
UPDATE users SET is_active = FALSE WHERE id = 5;
```

## Real-World Examples

### Example 1: Update a user's email
```sql
UPDATE users
SET email = 'newemail@example.com'
WHERE id = 1;
```

### Example 2: Give all employees in a department a 10% raise
```sql
UPDATE employees
SET salary = salary * 1.10
WHERE department_id = 3;
```

### Example 3: Update multiple columns at once
```sql
UPDATE products
SET 
    price = 899.99,
    stock = stock - 1,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 42;
```

### Example 4: Update based on another table's data
```sql
-- Mark orders as 'shipped' for all premium customers
UPDATE orders
SET status = 'shipped'
WHERE customer_id IN (
    SELECT id FROM customers WHERE tier = 'premium'
);
```

### Example 5: Conditional update using CASE
```sql
UPDATE products
SET category = CASE
    WHEN price > 500 THEN 'premium'
    WHEN price > 100 THEN 'standard'
    ELSE 'budget'
END;
```

## Safe UPDATE Practice
Before running UPDATE, run SELECT first to see what will be affected:
```sql
-- Step 1: Check what you're about to update
SELECT * FROM employees WHERE department_id = 3;

-- Step 2: If it looks right, run the update
UPDATE employees SET salary = salary * 1.10 WHERE department_id = 3;
```

---
> Next: [04 - DELETE](./04_delete.md)
