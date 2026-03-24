-- ============================================================
-- 05_Joins — Practice Queries
-- Topics: INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL JOIN, SELF JOIN
-- ============================================================

-- SETUP
CREATE TABLE customers (
    id   INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50),
    tier VARCHAR(20) DEFAULT 'standard'
);

CREATE TABLE products (
    id       INT PRIMARY KEY,
    name     VARCHAR(100),
    price    DECIMAL(10,2),
    category VARCHAR(50)
);

CREATE TABLE orders (
    id          INT PRIMARY KEY,
    customer_id INT,
    product_id  INT,
    quantity    INT,
    total       DECIMAL(10,2),
    status      VARCHAR(20),
    order_date  DATE
);

CREATE TABLE employees (
    id         INT PRIMARY KEY,
    name       VARCHAR(100),
    department VARCHAR(50),
    salary     DECIMAL(10,2),
    manager_id INT   -- self-referencing
);

INSERT INTO customers VALUES
(1, 'Alice Johnson', 'New York', 'premium'),
(2, 'Bob Smith',     'Chicago',  'standard'),
(3, 'Carol White',   'Houston',  'premium'),
(4, 'David Brown',   'Miami',    'standard');

INSERT INTO products VALUES
(1, 'Laptop',     1200.00, 'Electronics'),
(2, 'Mouse',        25.00, 'Electronics'),
(3, 'Keyboard',     75.00, 'Electronics'),
(4, 'Desk Chair',  350.00, 'Furniture'),
(5, 'Monitor',     450.00, 'Electronics');

INSERT INTO orders VALUES
(1, 1, 1, 1, 1200.00, 'delivered', '2024-01-10'),
(2, 1, 2, 2,   50.00, 'delivered', '2024-01-15'),
(3, 2, 3, 1,   75.00, 'shipped',   '2024-02-01'),
(4, 3, 5, 1,  450.00, 'pending',   '2024-02-10'),
(5, 1, 4, 1,  350.00, 'delivered', '2024-03-01'),
(6, 99,1, 1, 1200.00, 'pending',   '2024-03-05'); -- orphan order

INSERT INTO employees VALUES
(1, 'Sarah CEO',    'Executive',   200000, NULL),
(2, 'Tom VP Eng',   'Engineering', 150000, 1),
(3, 'Alice Dev',    'Engineering',  90000, 2),
(4, 'Bob Dev',      'Engineering',  85000, 2),
(5, 'Carol HR',     'HR',           70000, 1),
(6, 'Dave Recruit', 'HR',           55000, 5);

-- ------------------------------------------------------------
-- EASY
-- ------------------------------------------------------------

-- Q1: INNER JOIN — Get all orders with customer names
SELECT c.name AS customer, o.id AS order_id, o.total, o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id;

-- Q2: INNER JOIN — Get orders with product names
SELECT o.id, p.name AS product, o.quantity, o.total
FROM orders o
INNER JOIN products p ON o.product_id = p.id;

-- Q3: LEFT JOIN — Get all customers and their orders (including those with no orders)
SELECT c.name, o.id AS order_id, o.total
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id;

-- ------------------------------------------------------------
-- MEDIUM
-- ------------------------------------------------------------

-- Q4: 3-table JOIN — customer name, product name, quantity, total
SELECT 
    c.name AS customer,
    p.name AS product,
    o.quantity,
    o.total,
    o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p  ON o.product_id  = p.id;

-- Q5: LEFT JOIN — Find customers who have NEVER placed an order
SELECT c.name, c.city
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

-- Q6: RIGHT JOIN — Find orders with no matching customer (orphan orders)
SELECT o.id AS order_id, o.total, c.name
FROM customers c
RIGHT JOIN orders o ON c.id = o.customer_id
WHERE c.id IS NULL;

-- Q7: SELF JOIN — Show each employee and their manager's name
SELECT 
    e.name AS employee,
    e.department,
    m.name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id
ORDER BY m.name, e.name;

-- Q8: Total spending per customer (only customers with orders)
SELECT 
    c.name,
    COUNT(o.id) AS order_count,
    SUM(o.total) AS total_spent
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;

-- ------------------------------------------------------------
-- HARD
-- ------------------------------------------------------------

-- Q9: Premium customers with their total spending and order count
SELECT 
    c.name,
    c.tier,
    COUNT(o.id) AS orders,
    COALESCE(SUM(o.total), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE c.tier = 'premium'
GROUP BY c.id, c.name, c.tier;

-- Q10: Products that have never been ordered
SELECT p.name, p.category, p.price
FROM products p
LEFT JOIN orders o ON p.id = o.product_id
WHERE o.id IS NULL;

-- Q11: SELF JOIN — Find all employees who report to the same manager
SELECT 
    e1.name AS employee1,
    e2.name AS employee2,
    m.name  AS shared_manager
FROM employees e1
INNER JOIN employees e2 ON e1.manager_id = e2.manager_id AND e1.id < e2.id
INNER JOIN employees m  ON e1.manager_id = m.id;

-- Q12: Full order report — customer, product, category, quantity, total, status
SELECT 
    c.name      AS customer,
    c.city,
    p.name      AS product,
    p.category,
    o.quantity,
    o.total,
    o.status,
    o.order_date
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p  ON o.product_id  = p.id
ORDER BY o.order_date DESC;
