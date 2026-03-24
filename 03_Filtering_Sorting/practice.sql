-- ============================================================
-- 03_Filtering_Sorting — Practice Queries
-- Topics: WHERE, AND/OR/NOT, LIKE, BETWEEN, IN, ORDER BY, LIMIT
-- ============================================================

-- SETUP
CREATE TABLE employees (
    id         INT PRIMARY KEY,
    name       VARCHAR(100),
    department VARCHAR(50),
    salary     DECIMAL(10,2),
    city       VARCHAR(50),
    hire_date  DATE,
    is_active  BOOLEAN DEFAULT TRUE
);

INSERT INTO employees VALUES
(1,  'Alice Johnson',  'Engineering', 85000, 'New York',    '2020-03-15', TRUE),
(2,  'Bob Smith',      'Marketing',   55000, 'Chicago',     '2019-07-01', TRUE),
(3,  'Carol White',    'Engineering', 92000, 'New York',    '2018-01-10', TRUE),
(4,  'David Brown',    'HR',          48000, 'Houston',     '2021-05-20', FALSE),
(5,  'Eve Davis',      'Engineering', 78000, 'Chicago',     '2022-02-14', TRUE),
(6,  'Frank Miller',   'Marketing',   61000, 'New York',    '2017-11-30', TRUE),
(7,  'Grace Wilson',   'Finance',     72000, 'Houston',     '2020-08-05', TRUE),
(8,  'Henry Moore',    'HR',          45000, 'Chicago',     '2023-01-01', TRUE),
(9,  'Iris Taylor',    'Finance',     88000, 'New York',    '2016-06-15', FALSE),
(10, 'Jack Anderson',  'Engineering', 95000, 'Los Angeles', '2015-09-22', TRUE);

-- ------------------------------------------------------------
-- EASY
-- ------------------------------------------------------------

-- Q1: Get all active employees
SELECT * FROM employees WHERE is_active = TRUE;

-- Q2: Get employees from New York
SELECT name, city, department FROM employees WHERE city = 'New York';

-- Q3: Get employees with salary greater than 70000
SELECT name, salary FROM employees WHERE salary > 70000;

-- Q4: Get employees NOT in Engineering
SELECT name, department FROM employees WHERE department != 'Engineering';

-- Q5: Get employees from New York AND in Engineering
SELECT name, city, department FROM employees 
WHERE city = 'New York' AND department = 'Engineering';

-- Q6: Get employees from Chicago OR Houston
SELECT name, city FROM employees WHERE city = 'Chicago' OR city = 'Houston';

-- ------------------------------------------------------------
-- MEDIUM
-- ------------------------------------------------------------

-- Q7: Find employees whose name starts with 'A'
SELECT * FROM employees WHERE name LIKE 'A%';

-- Q8: Find employees whose name contains 'son'
SELECT * FROM employees WHERE name LIKE '%son';

-- Q9: Find employees with salary between 60000 and 90000
SELECT name, salary FROM employees WHERE salary BETWEEN 60000 AND 90000;

-- Q10: Find employees hired between 2019 and 2021
SELECT name, hire_date FROM employees 
WHERE hire_date BETWEEN '2019-01-01' AND '2021-12-31';

-- Q11: Find employees in Engineering, Finance, or HR
SELECT name, department FROM employees 
WHERE department IN ('Engineering', 'Finance', 'HR');

-- Q12: Find employees NOT in New York or Chicago
SELECT name, city FROM employees WHERE city NOT IN ('New York', 'Chicago');

-- Q13: Sort all employees by salary (highest first)
SELECT name, salary FROM employees ORDER BY salary DESC;

-- Q14: Sort employees by department, then by name alphabetically
SELECT name, department FROM employees ORDER BY department ASC, name ASC;

-- Q15: Get the top 3 highest-paid employees
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3;

-- ------------------------------------------------------------
-- HARD
-- ------------------------------------------------------------

-- Q16: Find active Engineering employees earning over 80000, sorted by salary
SELECT name, salary, department
FROM employees
WHERE department = 'Engineering' AND salary > 80000 AND is_active = TRUE
ORDER BY salary DESC;

-- Q17: Find employees hired in the last 3 years (from 2023)
SELECT name, hire_date FROM employees
WHERE hire_date >= DATE_SUB('2023-01-01', INTERVAL 3 YEAR);

-- Q18: Pagination — get employees 4 through 7 (sorted by id)
SELECT * FROM employees ORDER BY id LIMIT 4 OFFSET 3;

-- Q19: Find employees whose name has exactly 10 characters
SELECT name FROM employees WHERE CHAR_LENGTH(name) = 10;

-- Q20: Find employees with salary NOT between 50000 and 80000, 
--      who are active, sorted by salary
SELECT name, salary, is_active
FROM employees
WHERE salary NOT BETWEEN 50000 AND 80000 AND is_active = TRUE
ORDER BY salary DESC;
