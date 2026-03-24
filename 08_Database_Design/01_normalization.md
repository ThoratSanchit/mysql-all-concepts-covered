# 01. Database Normalization

## What is Normalization?
Normalization is the process of organizing a database to reduce data redundancy and improve data integrity.

Think of it as cleaning up a messy spreadsheet into a well-structured database.

## Why Normalize?
- Eliminate duplicate data
- Prevent update anomalies
- Make data consistent
- Save storage space

---

## The Problem — Unnormalized Table

Imagine this single table for an online store:

| order_id | customer_name | customer_email | customer_city | product1 | price1 | product2 | price2 |
|----------|--------------|----------------|---------------|----------|--------|----------|--------|
| 1 | Alice | alice@mail.com | NYC | Laptop | 1200 | Mouse | 25 |
| 2 | Alice | alice@mail.com | NYC | Keyboard | 75 | NULL | NULL |
| 3 | Bob | bob@mail.com | Chicago | Monitor | 450 | NULL | NULL |

Problems:
- Alice's email stored twice — update one, forget the other
- What if Alice orders 5 products? Need product3, product4, product5 columns
- Empty cells waste space

---

## 1NF — First Normal Form

### Rules:
1. Each column must contain atomic (indivisible) values
2. Each column must contain values of the same type
3. Each row must be unique (have a primary key)
4. No repeating groups of columns

### Fix: Split repeating groups into rows

**Before (violates 1NF):**
| order_id | customer | products |
|----------|----------|----------|
| 1 | Alice | Laptop, Mouse |

**After (1NF):**
| order_id | customer | product |
|----------|----------|---------|
| 1 | Alice | Laptop |
| 1 | Alice | Mouse |

```sql
-- 1NF compliant table
CREATE TABLE order_items (
    order_id   INT,
    customer   VARCHAR(100),
    product    VARCHAR(100),
    price      DECIMAL(10,2),
    PRIMARY KEY (order_id, product)
);
```

---

## 2NF — Second Normal Form

### Rules:
1. Must be in 1NF
2. Every non-key column must depend on the ENTIRE primary key (no partial dependencies)

This only applies when you have a composite primary key.

**Before (violates 2NF):**
| order_id | product_id | customer_name | product_name | quantity |
|----------|------------|---------------|--------------|----------|
| 1 | 101 | Alice | Laptop | 1 |

- `customer_name` depends only on `order_id` (partial dependency)
- `product_name` depends only on `product_id` (partial dependency)
- Only `quantity` depends on BOTH (order_id + product_id)

**After (2NF):**
```sql
CREATE TABLE orders (
    id          INT PRIMARY KEY,
    customer_id INT,
    order_date  DATE
);

CREATE TABLE products (
    id   INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE order_items (
    order_id   INT,
    product_id INT,
    quantity   INT,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id)   REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

---

## 3NF — Third Normal Form

### Rules:
1. Must be in 2NF
2. No transitive dependencies (non-key column depending on another non-key column)

**Before (violates 3NF):**
| employee_id | name | department_id | department_name | department_location |
|-------------|------|---------------|-----------------|---------------------|
| 1 | Alice | 10 | Engineering | Building A |

- `department_name` and `department_location` depend on `department_id`, not on `employee_id`
- This is a transitive dependency

**After (3NF):**
```sql
CREATE TABLE departments (
    id       INT PRIMARY KEY,
    name     VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE employees (
    id            INT PRIMARY KEY,
    name          VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);
```

---

## Summary

| Normal Form | Rule |
|-------------|------|
| 1NF | Atomic values, no repeating groups |
| 2NF | No partial dependencies on composite key |
| 3NF | No transitive dependencies |

---
> Next: [02 - ER Diagrams](./02_er_diagrams.md)
