-- ============================================================
-- 07_Advanced — Practice Queries
-- Topics: Window Functions, ROW_NUMBER, RANK, CTE, Views, Indexes
-- ============================================================

-- SETUP
CREATE TABLE emp (
    id         INT PRIMARY KEY,
    name       VARCHAR(100),
    department VARCHAR(50),
    salary     DECIMAL(10,2),
    hire_date  DATE
);

INSERT INTO emp VALUES
(1,  'Alice',   'Engineering', 95000, '2020-01-15'),
(2,  'Bob',     'Engineering', 85000, '2019-03-10'),
(3,  'Carol',   'Engineering', 78000, '2021-07-01'),
(4,  'David',   'Marketing',   62000, '2020-05-20'),
(5,  'Eve',     'Marketing',   58000, '2022-01-10'),
(6,  'Frank',   'Marketing',   62000, '2018-11-30'),
(7,  'Grace',   'Finance',     88000, '2017-06-15'),
(8,  'Henry',   'Finance',     72000, '2021-09-01'),
(9,  'Iris',    'HR',          55000, '2023-02-14'),
(10, 'Jack',    'HR',          48000, '2022-08-05');

-- ------------------------------------------------------------
-- WINDOW FUNCTIONS
-- ------------------------------------------------------------

-- Q1: Assign row numbers to employees ordered by salary (highest first)
SELECT name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num
FROM emp;

-- Q2: Rank employees by salary within each department
SELECT name, department, salary,
       RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank
FROM emp;

-- Q3: DENSE_RANK — notice no gaps when salaries tie (David & Frank both 62000)
SELECT name, department, salary,
       RANK()       OVER (ORDER BY salary DESC) AS rank_gaps,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS rank_no_gaps
FROM emp;

-- Q4: Get the top earner in each department using ROW_NUMBER
SELECT name, department, salary
FROM (
    SELECT name, department, salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
    FROM emp
) ranked
WHERE rn = 1;

-- Q5: Running total of salaries ordered by hire date
SELECT name, hire_date, salary,
       SUM(salary) OVER (ORDER BY hire_date) AS running_total
FROM emp;

-- Q6: Show each employee's salary vs department average
SELECT 
    name,
    department,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS dept_avg,
    salary - ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS diff_from_avg
FROM emp;

-- Q7: Divide employees into 3 salary tiers using NTILE
SELECT name, salary,
       NTILE(3) OVER (ORDER BY salary DESC) AS salary_tier
FROM emp;

-- ------------------------------------------------------------
-- CTEs
-- ------------------------------------------------------------

-- Q8: Use a CTE to find employees earning above company average
WITH company_avg AS (
    SELECT AVG(salary) AS avg_sal FROM emp
)
SELECT e.name, e.salary, ca.avg_sal
FROM emp e, company_avg ca
WHERE e.salary > ca.avg_sal
ORDER BY e.salary DESC;

-- Q9: Multiple CTEs — high earners in Engineering
WITH 
high_earners AS (
    SELECT * FROM emp WHERE salary > 80000
),
eng_high AS (
    SELECT * FROM high_earners WHERE department = 'Engineering'
)
SELECT name, salary FROM eng_high ORDER BY salary DESC;

-- Q10: CTE for department summary
WITH dept_stats AS (
    SELECT 
        department,
        COUNT(*) AS headcount,
        ROUND(AVG(salary), 2) AS avg_salary,
        MAX(salary) AS max_salary
    FROM emp
    GROUP BY department
)
SELECT * FROM dept_stats ORDER BY avg_salary DESC;

-- ------------------------------------------------------------
-- VIEWS
-- ------------------------------------------------------------

-- Q11: Create a view for department salary summary
CREATE VIEW dept_salary_summary AS
SELECT 
    department,
    COUNT(*) AS headcount,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary
FROM emp
GROUP BY department;

-- Use the view
SELECT * FROM dept_salary_summary WHERE avg_salary > 70000;

-- Q12: Create a view for senior employees (hired before 2021)
CREATE VIEW senior_employees AS
SELECT id, name, department, salary, hire_date
FROM emp
WHERE hire_date < '2021-01-01';

SELECT * FROM senior_employees ORDER BY hire_date;

-- ------------------------------------------------------------
-- INDEXES
-- ------------------------------------------------------------

-- Q13: Create an index on department for faster filtering
CREATE INDEX idx_emp_department ON emp(department);

-- Q14: Create a composite index for department + salary queries
CREATE INDEX idx_emp_dept_salary ON emp(department, salary);

-- Q15: Create a unique index on employee name (if names are unique)
-- CREATE UNIQUE INDEX idx_emp_name ON emp(name);

-- Q16: Drop an index
-- DROP INDEX idx_emp_department ON emp;
