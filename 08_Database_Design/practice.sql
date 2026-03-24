-- ============================================================
-- 08_Database_Design — Practice Queries
-- Topics: Normalization, ER Diagrams, Schema Design
-- ============================================================

-- ------------------------------------------------------------
-- EXERCISE 1: Fix a 1NF violation
-- The table below stores multiple phone numbers in one column.
-- Redesign it to be 1NF compliant.
-- ------------------------------------------------------------

-- BAD (violates 1NF):
-- CREATE TABLE contacts_bad (
--     id INT, name VARCHAR(100), phones VARCHAR(200)
--     -- phones = '555-1234, 555-5678'  <-- not atomic!
-- );

-- GOOD (1NF compliant):
CREATE TABLE contacts (
    id   INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE contact_phones (
    id         INT PRIMARY KEY,
    contact_id INT NOT NULL,
    phone      VARCHAR(20) NOT NULL,
    type       ENUM('mobile', 'home', 'work') DEFAULT 'mobile',
    FOREIGN KEY (contact_id) REFERENCES contacts(id)
);

-- ------------------------------------------------------------
-- EXERCISE 2: Fix a 2NF violation
-- order_items table has partial dependency on product_name
-- ------------------------------------------------------------

-- BAD (violates 2NF):
-- CREATE TABLE order_items_bad (
--     order_id     INT,
--     product_id   INT,
--     product_name VARCHAR(100),  -- depends only on product_id!
--     quantity     INT,
--     PRIMARY KEY (order_id, product_id)
-- );

-- GOOD (2NF compliant): product_name lives in products table
CREATE TABLE products_2nf (
    id    INT PRIMARY KEY,
    name  VARCHAR(100) NOT NULL,
    price DECIMAL(10,2)
);

CREATE TABLE order_items_2nf (
    order_id   INT,
    product_id INT,
    quantity   INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (product_id) REFERENCES products_2nf(id)
);

-- ------------------------------------------------------------
-- EXERCISE 3: Fix a 3NF violation
-- employees table has transitive dependency via zip_code → city
-- ------------------------------------------------------------

-- BAD (violates 3NF):
-- CREATE TABLE employees_bad (
--     id       INT PRIMARY KEY,
--     name     VARCHAR(100),
--     zip_code VARCHAR(10),
--     city     VARCHAR(50),   -- depends on zip_code, not employee id!
--     state    VARCHAR(2)     -- also depends on zip_code!
-- );

-- GOOD (3NF compliant):
CREATE TABLE zip_codes (
    zip_code VARCHAR(10) PRIMARY KEY,
    city     VARCHAR(50),
    state    VARCHAR(2)
);

CREATE TABLE employees_3nf (
    id       INT PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    zip_code VARCHAR(10),
    FOREIGN KEY (zip_code) REFERENCES zip_codes(zip_code)
);

-- ------------------------------------------------------------
-- EXERCISE 4: Design a complete normalized schema
-- for a Library Management System
-- ------------------------------------------------------------

CREATE TABLE authors (
    id   INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    bio  TEXT
);

CREATE TABLE books (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    title        VARCHAR(200) NOT NULL,
    isbn         VARCHAR(20) UNIQUE,
    published_year INT,
    genre        VARCHAR(50)
);

-- Many-to-Many: books ↔ authors
CREATE TABLE book_authors (
    book_id   INT,
    author_id INT,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id)   REFERENCES books(id),
    FOREIGN KEY (author_id) REFERENCES authors(id)
);

CREATE TABLE members (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    joined_at  DATE DEFAULT CURRENT_DATE,
    is_active  BOOLEAN DEFAULT TRUE
);

CREATE TABLE loans (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    book_id     INT NOT NULL,
    member_id   INT NOT NULL,
    loaned_at   DATE DEFAULT CURRENT_DATE,
    due_date    DATE NOT NULL,
    returned_at DATE,
    FOREIGN KEY (book_id)   REFERENCES books(id),
    FOREIGN KEY (member_id) REFERENCES members(id)
);

-- ------------------------------------------------------------
-- EXERCISE 5: Query the library schema
-- ------------------------------------------------------------

-- Q1: Find all books currently on loan (not returned)
SELECT b.title, m.name AS borrower, l.due_date
FROM loans l
JOIN books b   ON l.book_id   = b.id
JOIN members m ON l.member_id = m.id
WHERE l.returned_at IS NULL;

-- Q2: Find overdue books (due date passed, not returned)
SELECT b.title, m.name, m.email, l.due_date
FROM loans l
JOIN books b   ON l.book_id   = b.id
JOIN members m ON l.member_id = m.id
WHERE l.returned_at IS NULL AND l.due_date < CURRENT_DATE;

-- Q3: Find members who have borrowed more than 2 books
SELECT m.name, COUNT(l.id) AS books_borrowed
FROM members m
JOIN loans l ON m.id = l.member_id
GROUP BY m.id, m.name
HAVING books_borrowed > 2;

-- Q4: Find books with multiple authors
SELECT b.title, COUNT(ba.author_id) AS author_count
FROM books b
JOIN book_authors ba ON b.id = ba.book_id
GROUP BY b.id, b.title
HAVING author_count > 1;
