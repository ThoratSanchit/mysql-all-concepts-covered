# 01. What is SQL?

## Simple Explanation
SQL stands for **Structured Query Language**. It is the standard language used to communicate with databases.

Think of a database like a giant Excel spreadsheet. SQL is the language you use to:
- Ask questions ("Show me all customers from New York")
- Add new data ("Add this new order")
- Update existing data ("Change the price of this product")
- Delete data ("Remove this old record")

## Where is SQL Used?
- Websites storing user accounts (Facebook, Twitter)
- Online stores managing products and orders (Amazon)
- Banks tracking transactions
- Hospitals storing patient records

## SQL vs NoSQL
| Feature | SQL (Relational) | NoSQL |
|---------|-----------------|-------|
| Structure | Tables with rows/columns | Documents, key-value, graphs |
| Schema | Fixed schema | Flexible schema |
| Examples | MySQL, PostgreSQL, SQLite | MongoDB, Redis, Cassandra |
| Best for | Structured data, relationships | Unstructured, large-scale data |

## Types of SQL Commands

### 1. DDL — Data Definition Language
Used to define/modify database structure.
```sql
CREATE TABLE users (...);
ALTER TABLE users ADD COLUMN age INT;
DROP TABLE users;
```

### 2. DML — Data Manipulation Language
Used to work with data inside tables.
```sql
INSERT INTO users VALUES (...);
SELECT * FROM users;
UPDATE users SET name = 'Alice';
DELETE FROM users WHERE id = 1;
```

### 3. DCL — Data Control Language
Used to control access/permissions.
```sql
GRANT SELECT ON users TO 'john';
REVOKE SELECT ON users FROM 'john';
```

### 4. TCL — Transaction Control Language
Used to manage transactions.
```sql
COMMIT;
ROLLBACK;
SAVEPOINT sp1;
```

## Real-World Example
Imagine you run an online bookstore. You have a `books` table:

| id | title | author | price |
|----|-------|--------|-------|
| 1 | Clean Code | Robert Martin | 35.00 |
| 2 | The Pragmatic Programmer | Hunt & Thomas | 40.00 |

To find all books under $40:
```sql
SELECT * FROM books WHERE price < 40;
```

---
> Next: [02 - DBMS vs RDBMS](./02_dbms_vs_rdbms.md)
