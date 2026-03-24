-- ============================================================
-- 01_Basics — Practice Queries
-- Topics: CREATE TABLE, Data Types, Constraints
-- ============================================================

-- ------------------------------------------------------------
-- SETUP: Create tables to practice with
-- ------------------------------------------------------------

CREATE TABLE departments (
    id   INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE employees (
    id            INT PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    salary        DECIMAL(10, 2) CHECK (salary > 0),
    department_id INT,
    hire_date     DATE DEFAULT CURRENT_DATE,
    is_active     BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

CREATE TABLE products (
    id          INT PRIMARY KEY,
    name        VARCHAR(200) NOT NULL,
    price       DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    stock       INT DEFAULT 0 CHECK (stock >= 0),
    category    ENUM('electronics', 'clothing', 'food', 'books') NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- EASY QUESTIONS
-- ------------------------------------------------------------

-- Q1: Create a table called 'customers' with:
--     id (primary key), name (not null), email (unique), 
--     phone (varchar), created_at (timestamp with default)
CREATE TABLE customers (
    id         INT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    phone      VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Q2: Create a table called 'categories' with id and name (unique, not null)
CREATE TABLE categories (
    id   INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Q3: Add a DEFAULT value of 'active' to a status column in customers
ALTER TABLE customers ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Q4: Add a CHECK constraint so phone length must be at least 7 characters
-- (MySQL approach)
ALTER TABLE customers ADD CONSTRAINT chk_phone CHECK (CHAR_LENGTH(phone) >= 7);

-- ------------------------------------------------------------
-- MEDIUM QUESTIONS
-- ------------------------------------------------------------

-- Q5: Create an 'orders' table that references both customers and products
CREATE TABLE orders (
    id          INT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT DEFAULT 1 CHECK (quantity > 0),
    order_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status      ENUM('pending', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Q6: Create a table with a composite primary key (student_id + course_id)
CREATE TABLE enrollments (
    student_id INT,
    course_id  INT,
    enrolled_at DATE DEFAULT CURRENT_DATE,
    grade       CHAR(2),
    PRIMARY KEY (student_id, course_id)
);

-- Q7: Modify the employees table to add a 'phone' column (nullable, varchar 20)
ALTER TABLE employees ADD COLUMN phone VARCHAR(20);

-- Q8: Drop the CHECK constraint on salary and re-add it with salary > 1000
ALTER TABLE employees DROP CHECK chk_salary;
ALTER TABLE employees ADD CONSTRAINT chk_salary CHECK (salary > 1000);

-- ------------------------------------------------------------
-- HARD QUESTIONS
-- ------------------------------------------------------------

-- Q9: Design a 'reviews' table for an e-commerce site
--     Must have: id, customer_id (FK), product_id (FK),
--     rating (1-5 only), comment (text, nullable),
--     created_at (auto timestamp), is_verified (default false)
CREATE TABLE reviews (
    id          INT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    rating      INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_verified BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Q10: Create an 'audit_log' table to track changes
--      Must store: id, table_name, record_id, action (INSERT/UPDATE/DELETE),
--      changed_by (varchar), changed_at (timestamp)
CREATE TABLE audit_log (
    id          INT PRIMARY KEY,
    table_name  VARCHAR(100) NOT NULL,
    record_id   INT NOT NULL,
    action      ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    changed_by  VARCHAR(100) NOT NULL,
    changed_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Q11: What happens if you try to insert a product with price = -5?
--      Answer: It will fail because of CHECK (price > 0)
--      Try it:
-- INSERT INTO products (id, name, price, category) VALUES (1, 'Test', -5, 'books');
-- Expected: ERROR - Check constraint 'chk_price' is violated.

-- Q12: Create a self-referencing table for an org chart (employee → manager)
CREATE TABLE org_chart (
    id         INT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    manager_id INT,                          -- NULL means top-level (CEO)
    FOREIGN KEY (manager_id) REFERENCES org_chart(id)
);
