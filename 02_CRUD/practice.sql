-- ============================================================
-- 02_CRUD — Practice Queries
-- Topics: INSERT, SELECT, UPDATE, DELETE
-- ============================================================

-- ------------------------------------------------------------
-- SETUP: Sample tables and data
-- ------------------------------------------------------------

CREATE TABLE users (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    city       VARCHAR(50),
    age        INT,
    is_active  BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id       INT PRIMARY KEY AUTO_INCREMENT,
    name     VARCHAR(200) NOT NULL,
    price    DECIMAL(10,2) NOT NULL,
    category VARCHAR(50),
    stock    INT DEFAULT 0
);

CREATE TABLE orders (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT,
    product_id  INT,
    quantity    INT DEFAULT 1,
    total       DECIMAL(10,2),
    status      VARCHAR(20) DEFAULT 'pending',
    order_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- EASY — INSERT
-- ------------------------------------------------------------

-- Q1: Insert 3 users into the users table
INSERT INTO users (name, email, city, age) VALUES
    ('Alice Johnson', 'alice@example.com', 'New York', 28),
    ('Bob Smith',     'bob@example.com',   'Chicago',  35),
    ('Carol White',   'carol@example.com', 'Houston',  22);

-- Q2: Insert products
INSERT INTO products (name, price, category, stock) VALUES
    ('Laptop Pro',    1299.99, 'electronics', 30),
    ('Wireless Mouse',  29.99, 'electronics', 150),
    ('Office Chair',   249.00, 'furniture',   20),
    ('Python Book',     44.99, 'books',       80),
    ('Running Shoes',   89.99, 'clothing',    60);

-- Q3: Insert an order for Alice (user_id=1) buying a Laptop (product_id=1)
INSERT INTO orders (user_id, product_id, quantity, total)
VALUES (1, 1, 1, 1299.99);

-- ------------------------------------------------------------
-- EASY — SELECT
-- ------------------------------------------------------------

-- Q4: Get all users
SELECT * FROM users;

-- Q5: Get only name and email of all users
SELECT name, email FROM users;

-- Q6: Get all products with their prices
SELECT name, price FROM products;

-- Q7: Get all distinct cities from users
SELECT DISTINCT city FROM users;

-- ------------------------------------------------------------
-- MEDIUM — SELECT with expressions
-- ------------------------------------------------------------

-- Q8: Show product name, original price, and price after 15% discount
SELECT 
    name,
    price AS original_price,
    ROUND(price * 0.85, 2) AS discounted_price
FROM products;

-- Q9: Show users with a greeting message
SELECT 
    CONCAT('Hello, ', name, '!') AS greeting,
    email
FROM users;

-- Q10: Count total number of users
SELECT COUNT(*) AS total_users FROM users;

-- Q11: Get total value of all products in stock
SELECT SUM(price * stock) AS total_inventory_value FROM products;

-- ------------------------------------------------------------
-- MEDIUM — UPDATE
-- ------------------------------------------------------------

-- Q12: Update Alice's city to 'Los Angeles'
UPDATE users SET city = 'Los Angeles' WHERE email = 'alice@example.com';

-- Q13: Increase all electronics prices by 5%
UPDATE products SET price = ROUND(price * 1.05, 2) WHERE category = 'electronics';

-- Q14: Mark order #1 as 'shipped'
UPDATE orders SET status = 'shipped' WHERE id = 1;

-- Q15: Deactivate users older than 30
UPDATE users SET is_active = FALSE WHERE age > 30;

-- ------------------------------------------------------------
-- MEDIUM — DELETE
-- ------------------------------------------------------------

-- Q16: Delete all cancelled orders
DELETE FROM orders WHERE status = 'cancelled';

-- Q17: Delete products with 0 stock
DELETE FROM products WHERE stock = 0;

-- ------------------------------------------------------------
-- HARD
-- ------------------------------------------------------------

-- Q18: Copy all inactive users into a backup table
CREATE TABLE users_backup AS SELECT * FROM users WHERE is_active = FALSE;

-- Q19: Update order totals based on current product prices
UPDATE orders o
JOIN products p ON o.product_id = p.id
SET o.total = p.price * o.quantity;

-- Q20: Soft delete — mark users as deleted instead of removing them
ALTER TABLE users ADD COLUMN deleted_at TIMESTAMP NULL;
UPDATE users SET deleted_at = CURRENT_TIMESTAMP WHERE is_active = FALSE;
SELECT * FROM users WHERE deleted_at IS NULL;  -- only active users
