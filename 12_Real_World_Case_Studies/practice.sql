-- ============================================================
-- 12_Real_World_Case_Studies — Practice Queries
-- Topics: E-commerce, Employee Management, Banking
-- ============================================================

-- ============================================================
-- SECTION A: E-COMMERCE
-- ============================================================

CREATE TABLE ec_customers (
    id   INT PRIMARY KEY, name VARCHAR(100), city VARCHAR(50), tier VARCHAR(20) DEFAULT 'standard'
);
CREATE TABLE ec_products (
    id INT PRIMARY KEY, name VARCHAR(100), price DECIMAL(10,2), category VARCHAR(50), stock INT
);
CREATE TABLE ec_orders (
    id INT PRIMARY KEY, customer_id INT, total DECIMAL(10,2), status VARCHAR(20), order_date DATE
);
CREATE TABLE ec_order_items (
    id INT PRIMARY KEY, order_id INT, product_id INT, quantity INT, unit_price DECIMAL(10,2)
);

INSERT INTO ec_customers VALUES
(1,'Alice','New York','premium'),(2,'Bob','Chicago','standard'),
(3,'Carol','Houston','premium'),(4,'David','Miami','standard');

INSERT INTO ec_products VALUES
(1,'Laptop',1200,'Electronics',15),(2,'Phone',800,'Electronics',30),
(3,'Chair',350,'Furniture',8),(4,'Book',45,'Books',100),(5,'Headphones',150,'Electronics',25);

INSERT INTO ec_orders VALUES
(1,1,1200,'delivered','2024-01-10'),(2,1,800,'delivered','2024-02-01'),
(3,2,350,'shipped','2024-02-15'),(4,3,1200,'delivered','2024-03-01'),
(5,3,150,'pending','2024-03-10'),(6,4,45,'delivered','2024-03-15'),
(7,1,150,'cancelled','2024-03-20');

INSERT INTO ec_order_items VALUES
(1,1,1,1,1200),(2,2,2,1,800),(3,3,3,1,350),
(4,4,1,1,1200),(5,5,5,1,150),(6,6,4,1,45),(7,7,5,1,150);

-- Q1: Top customers by total spending (delivered orders only)
SELECT 
    c.name, c.tier,
    COUNT(o.id) AS orders,
    SUM(oi.unit_price * oi.quantity) AS total_spent
FROM ec_customers c
JOIN ec_orders o ON c.id = o.customer_id
JOIN ec_order_items oi ON o.id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY c.id, c.name, c.tier
ORDER BY total_spent DESC;

-- Q2: Best-selling products by quantity
SELECT 
    p.name, p.category,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM ec_products p
JOIN ec_order_items oi ON p.id = oi.product_id
JOIN ec_orders o ON oi.order_id = o.id
WHERE o.status != 'cancelled'
GROUP BY p.id, p.name, p.category
ORDER BY units_sold DESC;

-- Q3: Revenue by category
SELECT 
    p.category,
    SUM(oi.quantity * oi.unit_price) AS revenue,
    COUNT(DISTINCT o.id) AS orders
FROM ec_products p
JOIN ec_order_items oi ON p.id = oi.product_id
JOIN ec_orders o ON oi.order_id = o.id
WHERE o.status = 'delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q4: Customers who never ordered
SELECT c.name, c.city
FROM ec_customers c
LEFT JOIN ec_orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

-- Q5: Cancellation rate per customer
SELECT 
    c.name,
    COUNT(o.id) AS total_orders,
    SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    ROUND(100.0 * SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) / COUNT(o.id), 1) AS cancel_pct
FROM ec_customers c
JOIN ec_orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY cancel_pct DESC;

-- ============================================================
-- SECTION B: EMPLOYEE MANAGEMENT
-- ============================================================

CREATE TABLE emp_mgmt (
    id INT PRIMARY KEY, name VARCHAR(100), department VARCHAR(50),
    salary DECIMAL(10,2), hire_date DATE, manager_id INT, is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO emp_mgmt VALUES
(1,'Sarah CEO','Executive',200000,'2015-01-01',NULL,TRUE),
(2,'Tom VP','Engineering',150000,'2016-03-15',1,TRUE),
(3,'Alice Dev','Engineering',90000,'2019-07-01',2,TRUE),
(4,'Bob Dev','Engineering',85000,'2020-01-10',2,TRUE),
(5,'Carol HR','HR',70000,'2017-05-20',1,TRUE),
(6,'Dave Recruit','HR',55000,'2021-09-01',5,TRUE),
(7,'Eve Finance','Finance',88000,'2018-11-15',1,FALSE);

-- Q6: Org chart with manager names
SELECT 
    e.name AS employee, e.department, e.salary,
    COALESCE(m.name, 'Top Level') AS manager
FROM emp_mgmt e
LEFT JOIN emp_mgmt m ON e.manager_id = m.id
ORDER BY e.department, e.salary DESC;

-- Q7: Department payroll summary
SELECT 
    department,
    COUNT(*) AS headcount,
    SUM(salary) AS total_payroll,
    ROUND(AVG(salary), 2) AS avg_salary
FROM emp_mgmt
WHERE is_active = TRUE
GROUP BY department
ORDER BY total_payroll DESC;

-- Q8: Rank employees by salary within department
SELECT 
    name, department, salary,
    RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank
FROM emp_mgmt
WHERE is_active = TRUE;

-- Q9: Employees earning above their department average
SELECT name, department, salary
FROM emp_mgmt e
WHERE salary > (
    SELECT AVG(salary) FROM emp_mgmt WHERE department = e.department AND is_active = TRUE
)
AND is_active = TRUE
ORDER BY department, salary DESC;

-- ============================================================
-- SECTION C: BANKING
-- ============================================================

CREATE TABLE bank_accts (
    id INT PRIMARY KEY, customer_name VARCHAR(100), account_type VARCHAR(20), balance DECIMAL(15,2)
);
CREATE TABLE bank_txns (
    id INT PRIMARY KEY, account_id INT, type VARCHAR(20), amount DECIMAL(15,2), txn_date DATE
);

INSERT INTO bank_accts VALUES
(1,'Alice','savings',15000),(2,'Alice','checking',3000),
(3,'Bob','savings',8000),(4,'Carol','checking',500);

INSERT INTO bank_txns VALUES
(1,1,'deposit',5000,'2024-01-05'),(2,1,'withdrawal',1000,'2024-01-10'),
(3,2,'deposit',2000,'2024-01-15'),(4,3,'withdrawal',500,'2024-02-01'),
(5,1,'deposit',3000,'2024-02-10'),(6,4,'withdrawal',200,'2024-02-15'),
(7,1,'withdrawal',800,'2024-03-01'),(8,3,'deposit',1500,'2024-03-05');

-- Q10: Total balance per customer
SELECT customer_name, SUM(balance) AS total_balance, COUNT(*) AS accounts
FROM bank_accts
GROUP BY customer_name
ORDER BY total_balance DESC;

-- Q11: Monthly transaction summary
SELECT 
    DATE_FORMAT(txn_date, '%Y-%m') AS month,
    type,
    COUNT(*) AS count,
    SUM(amount) AS total_amount
FROM bank_txns
GROUP BY DATE_FORMAT(txn_date, '%Y-%m'), type
ORDER BY month, type;

-- Q12: Running balance for account 1
SELECT 
    txn_date, type, amount,
    SUM(CASE WHEN type = 'deposit' THEN amount ELSE -amount END)
        OVER (ORDER BY txn_date, id) AS running_balance
FROM bank_txns
WHERE account_id = 1
ORDER BY txn_date;

-- Q13: Accounts with more withdrawals than deposits
SELECT 
    account_id,
    SUM(CASE WHEN type = 'deposit' THEN 1 ELSE 0 END) AS deposits,
    SUM(CASE WHEN type = 'withdrawal' THEN 1 ELSE 0 END) AS withdrawals
FROM bank_txns
GROUP BY account_id
HAVING withdrawals > deposits;
