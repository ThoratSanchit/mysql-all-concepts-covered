-- ============================================================
-- 09_Transactions — Practice Queries
-- Topics: START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT, ACID
-- ============================================================

-- SETUP
CREATE TABLE accounts (
    id      INT PRIMARY KEY,
    name    VARCHAR(100),
    balance DECIMAL(10,2) CHECK (balance >= 0)
);

CREATE TABLE transfer_log (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    from_acc    INT,
    to_acc      INT,
    amount      DECIMAL(10,2),
    transferred_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO accounts VALUES
(1, 'Alice', 5000.00),
(2, 'Bob',   3000.00),
(3, 'Carol', 1500.00);

-- ------------------------------------------------------------
-- EASY
-- ------------------------------------------------------------

-- Q1: Simple COMMIT — transfer $500 from Alice to Bob
START TRANSACTION;
    UPDATE accounts SET balance = balance - 500 WHERE id = 1;
    UPDATE accounts SET balance = balance + 500 WHERE id = 2;
    INSERT INTO transfer_log (from_acc, to_acc, amount) VALUES (1, 2, 500);
COMMIT;

-- Verify
SELECT * FROM accounts;

-- Q2: Simple ROLLBACK — simulate a failed transfer
START TRANSACTION;
    UPDATE accounts SET balance = balance - 200 WHERE id = 2;
    UPDATE accounts SET balance = balance + 200 WHERE id = 3;
    -- Imagine an error occurred here
ROLLBACK;

-- Verify balances are unchanged
SELECT * FROM accounts;

-- ------------------------------------------------------------
-- MEDIUM
-- ------------------------------------------------------------

-- Q3: SAVEPOINT — multi-step order with partial rollback
CREATE TABLE demo_orders (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    total       DECIMAL(10,2),
    status      VARCHAR(20) DEFAULT 'pending'
);

CREATE TABLE demo_items (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    order_id   INT,
    product    VARCHAR(100),
    quantity   INT
);

START TRANSACTION;

    INSERT INTO demo_orders (customer_id, total) VALUES (1, 150.00);
    SAVEPOINT order_created;

    INSERT INTO demo_items (order_id, product, quantity) VALUES (LAST_INSERT_ID(), 'Laptop Bag', 1);
    SAVEPOINT items_added;

    -- Simulate wrong data entry
    INSERT INTO demo_items (order_id, product, quantity) VALUES (1, 'WRONG ITEM', 99);

    -- Undo only the wrong item
    ROLLBACK TO SAVEPOINT items_added;

    -- Add correct item
    INSERT INTO demo_items (order_id, product, quantity) VALUES (1, 'Mouse Pad', 2);

COMMIT;

SELECT * FROM demo_orders;
SELECT * FROM demo_items;

-- Q4: Transaction with a CHECK constraint violation (demonstrates ROLLBACK)
START TRANSACTION;
    UPDATE accounts SET balance = balance - 10000 WHERE id = 3;
    -- This will fail: Carol only has 1500, CHECK (balance >= 0) will trigger
    -- The transaction will be rolled back automatically on error
ROLLBACK;  -- explicit rollback for safety

-- ------------------------------------------------------------
-- HARD
-- ------------------------------------------------------------

-- Q5: Full e-commerce order transaction
CREATE TABLE inventory (
    product_id INT PRIMARY KEY,
    product    VARCHAR(100),
    stock      INT CHECK (stock >= 0)
);

INSERT INTO inventory VALUES (1, 'Laptop', 5), (2, 'Phone', 10);

START TRANSACTION;

    -- Step 1: Create order
    INSERT INTO demo_orders (customer_id, total) VALUES (2, 1200.00);
    SET @new_order_id = LAST_INSERT_ID();

    -- Step 2: Add item
    INSERT INTO demo_items (order_id, product, quantity)
    VALUES (@new_order_id, 'Laptop', 1);

    -- Step 3: Reduce inventory
    UPDATE inventory SET stock = stock - 1 WHERE product_id = 1;

    -- Step 4: Verify stock didn't go negative (check manually)
    -- SELECT stock FROM inventory WHERE product_id = 1;
    -- If stock < 0, ROLLBACK; else COMMIT;

COMMIT;

SELECT * FROM inventory;

-- Q6: Demonstrate ACID — Isolation
-- In a real scenario, run these in two separate sessions to see isolation:
-- Session 1:
-- START TRANSACTION;
-- UPDATE accounts SET balance = balance - 100 WHERE id = 1;
-- (don't commit yet)

-- Session 2:
-- SELECT * FROM accounts WHERE id = 1;
-- (will see OLD balance because Session 1 hasn't committed)

-- Session 1:
-- COMMIT;

-- Session 2:
-- SELECT * FROM accounts WHERE id = 1;
-- (now sees NEW balance)
