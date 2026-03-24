# 01. SQL Joins — Complete Guide

## What are Joins?
Joins combine rows from two or more tables based on a related column. They're how you query data spread across multiple tables.

## Sample Tables Used in Examples

```sql
-- customers table
id | name          | city
1  | Alice Johnson | New York
2  | Bob Smith     | Chicago
3  | Carol White   | Houston
4  | David Brown   | Miami

-- orders table
id | customer_id | product    | total
1  | 1           | Laptop     | 1200
2  | 1           | Mouse      | 25
3  | 2           | Keyboard   | 75
4  | 5           | Monitor    | 450   -- customer_id 5 doesn't exist!
```

---

## 1. INNER JOIN
Returns only rows where there is a match in BOTH tables.

```sql
SELECT customers.name, orders.product, orders.total
FROM customers
INNER JOIN orders ON customers.id = orders.customer_id;
```

Result: Only Alice and Bob (Carol and David have no orders, order #4 has no matching customer)

```
name          | product  | total
Alice Johnson | Laptop   | 1200
Alice Johnson | Mouse    | 25
Bob Smith     | Keyboard | 75
```

Real-world use: "Show me all customers and their orders" (only customers who have orders)

---

## 2. LEFT JOIN (LEFT OUTER JOIN)
Returns ALL rows from the LEFT table, and matching rows from the right. Non-matching right rows show NULL.

```sql
SELECT customers.name, orders.product, orders.total
FROM customers
LEFT JOIN orders ON customers.id = orders.customer_id;
```

Result: All customers, even those without orders:
```
name          | product  | total
Alice Johnson | Laptop   | 1200
Alice Johnson | Mouse    | 25
Bob Smith     | Keyboard | 75
Carol White   | NULL     | NULL   -- no orders
David Brown   | NULL     | NULL   -- no orders
```

Real-world use: "Show me ALL customers, and their orders if they have any"

---

## 3. RIGHT JOIN (RIGHT OUTER JOIN)
Returns ALL rows from the RIGHT table, and matching rows from the left.

```sql
SELECT customers.name, orders.product, orders.total
FROM customers
RIGHT JOIN orders ON customers.id = orders.customer_id;
```

Result: All orders, even those without a matching customer:
```
name          | product  | total
Alice Johnson | Laptop   | 1200
Alice Johnson | Mouse    | 25
Bob Smith     | Keyboard | 75
NULL          | Monitor  | 450   -- no matching customer
```

Real-world use: "Show me ALL orders, and customer info if available"

---

## 4. FULL JOIN (FULL OUTER JOIN)
Returns ALL rows from BOTH tables. NULLs where there's no match.

```sql
-- MySQL doesn't support FULL JOIN directly, use UNION:
SELECT customers.name, orders.product
FROM customers LEFT JOIN orders ON customers.id = orders.customer_id
UNION
SELECT customers.name, orders.product
FROM customers RIGHT JOIN orders ON customers.id = orders.customer_id;
```

Real-world use: "Show me everything — all customers and all orders"

---

## 5. SELF JOIN
A table joined with itself. Useful for hierarchical data.

```sql
-- Find employees and their managers (same table)
SELECT 
    e.name AS employee,
    m.name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id;
```

Real-world use: Org charts, category hierarchies, friend relationships

---

## Using Aliases for Cleaner Queries
```sql
-- Without aliases (verbose)
SELECT customers.name, orders.product, orders.total
FROM customers INNER JOIN orders ON customers.id = orders.customer_id;

-- With aliases (clean)
SELECT c.name, o.product, o.total
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id;
```

## Joining 3+ Tables
```sql
SELECT 
    c.name AS customer,
    p.name AS product,
    o.quantity,
    o.total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p  ON o.product_id  = p.id
WHERE o.status = 'delivered';
```

---
> Next: [Practice Queries](./practice.sql)
