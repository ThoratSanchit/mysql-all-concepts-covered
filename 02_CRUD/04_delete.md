# 04. DELETE — Removing Data

## What is DELETE?
`DELETE` removes rows from a table. Like UPDATE, always use `WHERE` unless you intentionally want to delete everything.

## Syntax
```sql
DELETE FROM table_name WHERE condition;
```

## ⚠️ Golden Rule
**Always use WHERE with DELETE.** Without it, you delete ALL rows.

```sql
-- ❌ DANGEROUS — deletes ALL rows in the table
DELETE FROM users;

-- ✅ SAFE — deletes only user with id = 5
DELETE FROM users WHERE id = 5;
```

## Real-World Examples

### Example 1: Delete a specific user
```sql
DELETE FROM users WHERE id = 101;
```

### Example 2: Delete old/expired records
```sql
-- Delete orders older than 2 years
DELETE FROM orders
WHERE order_date < DATE_SUB(CURRENT_DATE, INTERVAL 2 YEAR);
```

### Example 3: Delete based on a condition
```sql
-- Remove all cancelled orders
DELETE FROM orders WHERE status = 'cancelled';
```

### Example 4: Delete using a subquery
```sql
-- Delete all orders from inactive customers
DELETE FROM orders
WHERE customer_id IN (
    SELECT id FROM customers WHERE is_active = FALSE
);
```

## DELETE vs TRUNCATE vs DROP

| Command | What it does | Can be rolled back? | Removes structure? |
|---------|-------------|--------------------|--------------------|
| DELETE | Removes specific rows | Yes (with transaction) | No |
| TRUNCATE | Removes ALL rows fast | No (in most DBs) | No |
| DROP | Removes entire table | No | Yes |

```sql
DELETE FROM logs WHERE created_at < '2023-01-01';  -- selective
TRUNCATE TABLE temp_data;                           -- wipe all rows fast
DROP TABLE old_table;                               -- remove table entirely
```

## Safe DELETE Practice
```sql
-- Step 1: Preview what will be deleted
SELECT * FROM orders WHERE status = 'cancelled';

-- Step 2: If correct, delete
DELETE FROM orders WHERE status = 'cancelled';
```

## Soft Delete Pattern (Best Practice)
Instead of actually deleting, mark records as deleted:
```sql
-- Add a deleted_at column
ALTER TABLE users ADD COLUMN deleted_at TIMESTAMP NULL;

-- "Delete" a user (soft delete)
UPDATE users SET deleted_at = CURRENT_TIMESTAMP WHERE id = 5;

-- Query only active users
SELECT * FROM users WHERE deleted_at IS NULL;
```
This preserves data history and allows recovery.

---
> Next: [Practice Queries](./practice.sql)
