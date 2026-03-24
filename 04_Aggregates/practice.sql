-- ============================================================
-- 04_Aggregates — Practice Queries
-- Topics: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
-- ============================================================

-- SETUP
CREATE TABLE sales (
    id          INT PRIMARY KEY,
    product     VARCHAR(100),
    category    VARCHAR(50),
    amount      DECIMAL(10,2),
    quantity    INT,
    region      VARCHAR(50),
    sale_date   DATE,
    salesperson VARCHAR(100)
);

INSERT INTO sales VALUES
(1,  'Laptop',      'Electronics', 1200.00, 1, 'North', '2024-01-05', 'Alice'),
(2,  'Phone',       'Electronics',  800.00, 2, 'South', '2024-01-10', 'Bob'),
(3,  'Desk Chair',  'Furniture',    350.00, 3, 'North', '2024-01-15', 'Alice'),
(4,  'Monitor',     'Electronics',  450.00, 1, 'East',  '2024-02-01', 'Carol'),
(5,  'Keyboard',    'Electronics',   80.00, 5, 'West',  '2024-02-05', 'Bob'),
(6,  'Bookshelf',   'Furniture',    200.00, 2, 'South', '2024-02-10', 'Alice'),
(7,  'Headphones',  'Electronics',  150.00, 4, 'North', '2024-02-15', 'Carol'),
(8,  'Standing Desk','Furniture',   600.00, 1, 'East',  '2024-03-01', 'Bob'),
(9,  'Webcam',      'Electronics',   90.00, 3, 'West',  '2024-03-05', 'Alice'),
(10, 'Lamp',        'Furniture',     75.00, 6, 'North', '2024-03-10', 'Carol'),
(11, 'Tablet',      'Electronics',  500.00, 2, 'South', '2024-03-15', 'Bob'),
(12, 'Sofa',        'Furniture',    900.00, 1, 'East',  '2024-03-20', 'Alice');

-- ------------------------------------------------------------
-- EASY
-- ------------------------------------------------------------

-- Q1: Count total number of sales records
SELECT COUNT(*) AS total_sales FROM sales;

-- Q2: Find the total revenue (amount * quantity)
SELECT SUM(amount * quantity) AS total_revenue FROM sales;

-- Q3: Find the average sale amount
SELECT ROUND(AVG(amount), 2) AS avg_sale FROM sales;

-- Q4: Find the most expensive and cheapest product
SELECT MAX(amount) AS most_expensive, MIN(amount) AS cheapest FROM sales;

-- Q5: Count how many sales each salesperson made
SELECT salesperson, COUNT(*) AS sales_count
FROM sales
GROUP BY salesperson;

-- ------------------------------------------------------------
-- MEDIUM
-- ------------------------------------------------------------

-- Q6: Total revenue per category
SELECT category, SUM(amount * quantity) AS total_revenue
FROM sales
GROUP BY category
ORDER BY total_revenue DESC;

-- Q7: Average sale amount per region
SELECT region, ROUND(AVG(amount), 2) AS avg_amount
FROM sales
GROUP BY region
ORDER BY avg_amount DESC;

-- Q8: Total quantity sold per product
SELECT product, SUM(quantity) AS total_qty
FROM sales
GROUP BY product
ORDER BY total_qty DESC;

-- Q9: Monthly revenue (group by month)
SELECT 
    MONTH(sale_date) AS month,
    SUM(amount * quantity) AS monthly_revenue
FROM sales
GROUP BY MONTH(sale_date)
ORDER BY month;

-- Q10: Salesperson performance — total revenue per person
SELECT 
    salesperson,
    COUNT(*) AS deals,
    SUM(amount * quantity) AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_deal_size
FROM sales
GROUP BY salesperson
ORDER BY total_revenue DESC;

-- Q11: Categories with total revenue over 2000
SELECT category, SUM(amount * quantity) AS total_revenue
FROM sales
GROUP BY category
HAVING total_revenue > 2000;

-- Q12: Salespersons who made more than 3 sales
SELECT salesperson, COUNT(*) AS sales_count
FROM sales
GROUP BY salesperson
HAVING sales_count > 3;

-- ------------------------------------------------------------
-- HARD
-- ------------------------------------------------------------

-- Q13: Find the top-selling product by quantity in each category
SELECT category, product, SUM(quantity) AS total_qty
FROM sales
GROUP BY category, product
ORDER BY category, total_qty DESC;

-- Q14: Revenue comparison — Electronics vs Furniture
SELECT 
    category,
    SUM(amount * quantity) AS revenue,
    ROUND(100.0 * SUM(amount * quantity) / (SELECT SUM(amount * quantity) FROM sales), 2) AS pct_of_total
FROM sales
GROUP BY category;

-- Q15: Find months where total revenue exceeded 3000
SELECT 
    MONTH(sale_date) AS month,
    SUM(amount * quantity) AS monthly_revenue
FROM sales
GROUP BY MONTH(sale_date)
HAVING monthly_revenue > 3000
ORDER BY month;

-- Q16: Salesperson with highest average deal size (only those with 3+ deals)
SELECT salesperson, ROUND(AVG(amount), 2) AS avg_deal
FROM sales
GROUP BY salesperson
HAVING COUNT(*) >= 3
ORDER BY avg_deal DESC
LIMIT 1;
