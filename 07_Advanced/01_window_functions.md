# 01. Window Functions

## What are Window Functions?
Window functions perform calculations across a set of rows related to the current row — without collapsing rows like GROUP BY does.

Think of it as: "Calculate something for each row, but look at a window of related rows."

## Syntax
```sql
function_name() OVER (
    PARTITION BY column   -- optional: divide into groups
    ORDER BY column       -- optional: define row order
)
```

---

## ROW_NUMBER()
Assigns a unique sequential number to each row within a partition.

```sql
-- Rank employees by salary within each department
SELECT 
    name,
    department,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS row_num
FROM employees;
```

Result:
```
name    | department  | salary | row_num
Alice   | Engineering | 95000  | 1
Bob     | Engineering | 85000  | 2
Carol   | Engineering | 78000  | 3
Grace   | Finance     | 88000  | 1
Iris    | Finance     | 72000  | 2
```

Real-world use: Get the top 1 employee per department:
```sql
SELECT name, department, salary
FROM (
    SELECT name, department, salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
    FROM employees
) ranked
WHERE rn = 1;
```

---

## RANK() and DENSE_RANK()
Both rank rows, but handle ties differently.

| Function | Tie Behavior | Example |
|----------|-------------|---------|
| RANK() | Skips numbers after tie | 1, 2, 2, 4 |
| DENSE_RANK() | No gaps after tie | 1, 2, 2, 3 |

```sql
SELECT 
    name,
    salary,
    RANK()       OVER (ORDER BY salary DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS rank_no_gaps
FROM employees;
```

---

## LAG() and LEAD()
Access values from previous or next rows.

```sql
-- Compare each month's revenue to the previous month
SELECT 
    month,
    revenue,
    LAG(revenue)  OVER (ORDER BY month) AS prev_month_revenue,
    LEAD(revenue) OVER (ORDER BY month) AS next_month_revenue,
    revenue - LAG(revenue) OVER (ORDER BY month) AS month_over_month_change
FROM monthly_sales;
```

---

## SUM() / AVG() as Window Functions
Running totals and moving averages:

```sql
-- Running total of sales
SELECT 
    order_date,
    total,
    SUM(total) OVER (ORDER BY order_date) AS running_total
FROM orders;

-- Cumulative average salary
SELECT 
    name,
    salary,
    ROUND(AVG(salary) OVER (ORDER BY salary), 2) AS running_avg
FROM employees;
```

---

## NTILE()
Divides rows into N equal buckets.

```sql
-- Divide employees into 4 salary quartiles
SELECT 
    name,
    salary,
    NTILE(4) OVER (ORDER BY salary) AS quartile
FROM employees;
```

---
> Next: [02 - CTEs and Views](./02_cte_views.md)
