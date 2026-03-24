# 01. Transactions — COMMIT, ROLLBACK, SAVEPOINT, ACID

## What is a Transaction?
A transaction is a group of SQL statements that are executed as a single unit. Either ALL of them succeed, or NONE of them do.

## Real-World Analogy
Think of a bank transfer:
1. Deduct $500 from Account A
2. Add $500 to Account B

If step 1 succeeds but step 2 fails (power outage, error), you've lost $500. A transaction ensures both steps happen together or neither does.

---

## ACID Properties

| Property | Meaning | Example |
|----------|---------|---------|
| Atomicity | All or nothing | Transfer either completes fully or not at all |
| Consistency | Data stays valid | Balance can't go negative if rule says so |
| Isolation | Transactions don't interfere | Two transfers don't corrupt each other |
| Durability | Committed data persists | After COMMIT, data survives crashes |

---

## Basic Transaction Syntax

```sql
START TRANSACTION;   -- or BEGIN;

-- your SQL statements here

COMMIT;    -- save all changes permanently
-- or
ROLLBACK;  -- undo all changes since START TRANSACTION
```

---

## COMMIT — Save Changes

```sql
START TRANSACTION;

UPDATE accounts SET balance = balance - 500 WHERE id = 1;  -- deduct from A
UPDATE accounts SET balance = balance + 500 WHERE id = 2;  -- add to B

COMMIT;  -- both updates are now permanent
```

---

## ROLLBACK — Undo Changes

```sql
START TRANSACTION;

UPDATE accounts SET balance = balance - 500 WHERE id = 1;

-- Something went wrong! Undo everything
ROLLBACK;  -- Account A balance is restored
```

### Practical ROLLBACK with error handling:
```sql
START TRANSACTION;

UPDATE inventory SET stock = stock - 1 WHERE product_id = 101;

-- Check if stock went negative
SELECT stock FROM inventory WHERE product_id = 101;
-- If stock < 0, rollback:
-- ROLLBACK;
-- Otherwise:
COMMIT;
```

---

## SAVEPOINT — Partial Rollback

Savepoints let you rollback to a specific point within a transaction, not all the way to the beginning.

```sql
START TRANSACTION;

INSERT INTO orders (customer_id, total) VALUES (1, 500);
SAVEPOINT after_order;   -- mark this point

INSERT INTO order_items (order_id, product_id, quantity) VALUES (LAST_INSERT_ID(), 5, 2);
SAVEPOINT after_items;

-- Oops, wrong shipping address
INSERT INTO shipments (order_id, address) VALUES (LAST_INSERT_ID(), 'Wrong Address');

ROLLBACK TO SAVEPOINT after_items;  -- undo only the shipment insert

-- Now insert correct shipment
INSERT INTO shipments (order_id, address) VALUES (1, 'Correct Address, NYC');

COMMIT;  -- save order + items + correct shipment
```

---

## Real-World Transaction Examples

### Example 1: E-commerce Order Placement
```sql
START TRANSACTION;

-- 1. Create the order
INSERT INTO orders (customer_id, total, status)
VALUES (42, 299.99, 'pending');

SET @order_id = LAST_INSERT_ID();

-- 2. Add order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (@order_id, 7, 1, 299.99);

-- 3. Reduce inventory
UPDATE products SET stock = stock - 1 WHERE id = 7;

-- 4. Charge the customer (payment record)
INSERT INTO payments (order_id, amount, method)
VALUES (@order_id, 299.99, 'credit_card');

COMMIT;  -- all 4 steps succeed together
```

### Example 2: Bank Transfer
```sql
START TRANSACTION;

UPDATE accounts SET balance = balance - 1000 WHERE account_no = 'ACC001';
UPDATE accounts SET balance = balance + 1000 WHERE account_no = 'ACC002';

-- Verify no negative balance
-- If OK:
COMMIT;
-- If not:
-- ROLLBACK;
```

---

## Auto-Commit
By default, MySQL runs each statement in its own transaction (auto-commit ON).

```sql
SET autocommit = 0;  -- turn off auto-commit
-- Now you must manually COMMIT or ROLLBACK

SET autocommit = 1;  -- turn back on
```

---
> Next: [Practice Queries](./practice.sql)
