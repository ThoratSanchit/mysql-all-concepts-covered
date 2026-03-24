# 02. Real-World Case Study — Employee Management System

## Scenario
You're an HR analyst. The database tracks employees, departments, salaries, and performance reviews.

## Business Questions & SQL Solutions

### 1. Show the org chart — each employee with their manager
```sql
SELECT 
    e.name AS employee,
    e.department,
    e.salary,
    COALESCE(m.name, 'No Manager (CEO)') AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id
ORDER BY e.department, e.name;
```

### 2. Which departments have the highest average salary?
```sql
SELECT 
    department,
    COUNT(*) AS headcount,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    SUM(salary) AS total_payroll
FROM employees
WHERE is_active = TRUE
GROUP BY department
ORDER BY avg_salary DESC;
```

### 3. Find employees due for a salary review (hired 2+ years ago, no raise in 1 year)
```sql
SELECT 
    e.name,
    e.department,
    e.salary,
    e.hire_date,
    DATEDIFF(CURRENT_DATE, e.hire_date) / 365 AS years_employed
FROM employees e
WHERE e.hire_date <= DATE_SUB(CURRENT_DATE, INTERVAL 2 YEAR)
  AND e.is_active = TRUE
ORDER BY years_employed DESC;
```

### 4. Rank employees by salary within each department
```sql
SELECT 
    name,
    department,
    salary,
    RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS dept_avg,
    salary - ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS vs_dept_avg
FROM employees
WHERE is_active = TRUE
ORDER BY department, dept_rank;
```

### 5. Find the top earner in each department
```sql
SELECT name, department, salary
FROM (
    SELECT name, department, salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
    FROM employees WHERE is_active = TRUE
) ranked
WHERE rn = 1;
```

### 6. Calculate total payroll cost by department
```sql
SELECT 
    department,
    COUNT(*) AS employees,
    SUM(salary) AS annual_payroll,
    ROUND(SUM(salary) / 12, 2) AS monthly_payroll,
    ROUND(100.0 * SUM(salary) / (SELECT SUM(salary) FROM employees WHERE is_active = TRUE), 2) AS pct_of_total
FROM employees
WHERE is_active = TRUE
GROUP BY department
ORDER BY annual_payroll DESC;
```

### 7. Find employees earning below the company median
```sql
WITH ranked AS (
    SELECT salary,
           NTILE(2) OVER (ORDER BY salary) AS half
    FROM employees WHERE is_active = TRUE
)
SELECT MAX(salary) AS median_salary FROM ranked WHERE half = 1;

-- Employees below median:
SELECT name, department, salary
FROM employees
WHERE is_active = TRUE
  AND salary < (
    SELECT MAX(salary) FROM (
        SELECT salary, NTILE(2) OVER (ORDER BY salary) AS half
        FROM employees WHERE is_active = TRUE
    ) t WHERE half = 1
  )
ORDER BY salary;
```

---
> Next: [03 - Banking System](./03_banking.md)
