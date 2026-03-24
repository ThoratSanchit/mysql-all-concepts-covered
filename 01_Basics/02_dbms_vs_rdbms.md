# 02. DBMS vs RDBMS

## What is a DBMS?
A **Database Management System (DBMS)** is software that stores, retrieves, and manages data.

Examples: File systems, XML databases, flat-file databases.

## What is an RDBMS?
A **Relational Database Management System (RDBMS)** is a type of DBMS where data is stored in **tables** (rows and columns) and tables can be **related** to each other.

Examples: MySQL, PostgreSQL, Oracle, SQL Server, SQLite.

## Key Differences

| Feature | DBMS | RDBMS |
|---------|------|-------|
| Data Storage | Files, hierarchical | Tables (rows & columns) |
| Relationships | No relationships between data | Tables can be linked via keys |
| Data Redundancy | High | Low (via normalization) |
| ACID Support | Not always | Yes |
| Examples | File System, XML DB | MySQL, PostgreSQL, Oracle |
| Query Language | No standard | SQL |

## Why RDBMS?

### Problem without RDBMS:
Imagine storing customer orders in a text file:
```
John, john@email.com, Laptop, 999, 2024-01-01
John, john@email.com, Mouse, 25, 2024-01-02
John, john@email.com, Keyboard, 75, 2024-01-03
```
John's email is repeated 3 times. If he changes his email, you update 3 places — error-prone!

### Solution with RDBMS:
```
customers table:          orders table:
id | name | email         id | customer_id | product | price
1  | John | j@email.com   1  | 1           | Laptop  | 999
                          2  | 1           | Mouse   | 25
```
Email stored once. Orders linked via `customer_id`. Update email in one place.

## Popular RDBMS Systems

| System | Best For |
|--------|----------|
| MySQL | Web applications, open source |
| PostgreSQL | Complex queries, open source |
| SQLite | Mobile apps, small projects |
| Oracle | Enterprise, large scale |
| SQL Server | Microsoft ecosystem |

---
> Next: [03 - Data Types](./03_data_types.md)
