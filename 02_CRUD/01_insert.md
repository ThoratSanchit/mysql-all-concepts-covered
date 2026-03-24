# 01. INSERT — Adding Data

## What is INSERT?
`INSERT` adds new rows into a table. It's how data gets into your database.

## Syntax

### Insert a single row
```sql
INSERT INTO table_name (column1, column2, column3)
VALUES (value1, value2, value3);
```

### Insert multiple rows at once
```sql
INSERT INTO table_name (column1, column2)
VALUES 
    (value1a, value2a),
    (value1b, value2b),
    (value1c, value2c);
```

## Real-World Examples

### Example 1: Add a new user
```sql
INSERT INTO users (id, name, email, created_at)
VALUES (1, 'Alice Johnson', 'alice@example.com', '2024-01-15');
```

### Example 2: Add multiple products at once
```sql
INSERT INTO products (id, name, price, category, stock)
VALUES 
    (1, 'iPhone 15',    999.99, 'electronics', 50),
    (2, 'Samsung TV',   799.00, 'electronics', 20),
    (3, 'Running Shoes', 89.99, 'clothing',    100),
    (4, 'Python Book',   45.00, 'books',       200);
```

### Example 3: Insert with DEFAULT values (skip optional columns)
```sql
-- created_at and is_active will use their DEFAULT values
INSERT INTO users (id, name, email)
VALUES (2, 'Bob Smith', 'bob@example.com');
```

### Example 4: Copy data from another table
```sql
-- Insert all inactive users into an archive table
INSERT INTO users_archive (id, name, email)
SELECT id, name, email FROM users WHERE is_active = FALSE;
```

## Common Mistakes

### ❌ Wrong — column count doesn't match values
```sql
INSERT INTO users (id, name, email) VALUES (1, 'Alice');
-- Error: Column count doesn't match value count
```

### ❌ Wrong — violating NOT NULL constraint
```sql
INSERT INTO users (id, email) VALUES (1, 'alice@example.com');
-- Error: 'name' cannot be null (if name is NOT NULL)
```

### ✅ Right — provide all required columns
```sql
INSERT INTO users (id, name, email) VALUES (1, 'Alice', 'alice@example.com');
```

## Tips
- Always specify column names — don't rely on column order
- Use `INSERT ... SELECT` to copy/migrate data between tables
- For auto-increment IDs, skip the `id` column entirely

---
> Next: [02 - SELECT](./02_select.md)
