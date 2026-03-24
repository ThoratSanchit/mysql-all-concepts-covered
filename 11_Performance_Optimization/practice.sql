-- ============================================================
-- 11_Performance_Optimization — Practice Queries
-- Topics: Indexing, Query Optimization, EXPLAIN
-- ============================================================

-- SETUP: Large-ish table simulation
CREATE TABLE orders_large (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    total       DECIMAL(10,2),
    status      VARCHAR(20),
    region      VARCHAR(50),
    order_date  DATE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- INDEXING EXERCISES
-- ------------------------------------------------------------

-- Q1: Check query performance BEFORE adding an index
EXPLAIN SELECT * FROM orders_large WHERE customer_id = 100;
-- Expected: type=ALL (full table scan) — bad for large tables

-- Q2: Add an index on customer_id (common JOIN/WHERE column)
CREATE INDEX idx_orders_customer ON orders_large(customer_id);

-- Now check again
EXPLAIN SELECT * FROM orders_large WHERE customer_id = 100;
-- Expected: type=ref, rows much lower — good!

-- Q3: Add index on order_date for date range queries
CREATE INDEX idx_orders_date ON orders_large(order_date);

EXPLAIN SELECT * FROM orders_large 
WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';

-- Q4: Composite index for status + region queries
CREATE INDEX idx_orders_status_region ON orders_large(status, region);

EXPLAIN SELECT * FROM orders_large WHERE status = 'pending' AND region = 'North';

-- Q5: Show all indexes on a table
SHOW INDEX FROM orders_large;

-- ------------------------------------------------------------
-- QUERY OPTIMIZATION EXERCISES
-- ------------------------------------------------------------

-- Q6: BAD vs GOOD — avoid SELECT *
-- BAD:
EXPLAIN SELECT * FROM orders_large WHERE status = 'delivered';

-- GOOD: select only needed columns
EXPLAIN SELECT id, customer_id, total FROM orders_large WHERE status = 'delivered';

-- Q7: BAD vs GOOD — avoid function on indexed column
-- BAD (index on order_date NOT used):
EXPLAIN SELECT * FROM orders_large WHERE YEAR(order_date) = 2024;

-- GOOD (index IS used):
EXPLAIN SELECT * FROM orders_large 
WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31';

-- Q8: BAD vs GOOD — IN vs EXISTS for large subqueries
-- BAD (IN with large subquery):
-- SELECT * FROM customers WHERE id IN (SELECT customer_id FROM orders_large WHERE total > 500);

-- GOOD (EXISTS stops at first match):
-- SELECT * FROM customers c
-- WHERE EXISTS (SELECT 1 FROM orders_large o WHERE o.customer_id = c.id AND o.total > 500);

-- Q9: BAD vs GOOD — leading wildcard
-- BAD (can't use index):
EXPLAIN SELECT * FROM orders_large WHERE status LIKE '%end%';

-- GOOD (can use index):
EXPLAIN SELECT * FROM orders_large WHERE status LIKE 'pend%';

-- Q10: Always use LIMIT for large result sets
-- BAD:
-- SELECT * FROM orders_large ORDER BY order_date DESC;

-- GOOD:
SELECT * FROM orders_large ORDER BY order_date DESC LIMIT 50;

-- ------------------------------------------------------------
-- EXECUTION PLAN ANALYSIS
-- ------------------------------------------------------------

-- Q11: Full EXPLAIN analysis
EXPLAIN SELECT 
    o.id,
    o.total,
    o.status
FROM orders_large o
WHERE o.customer_id = 42
  AND o.status = 'delivered'
ORDER BY o.order_date DESC
LIMIT 10;

-- Q12: EXPLAIN with JOIN
-- EXPLAIN SELECT o.id, o.total
-- FROM orders_large o
-- JOIN customers c ON o.customer_id = c.id
-- WHERE c.city = 'New York';

-- Q13: Drop unused indexes (they slow down writes)
-- DROP INDEX idx_orders_status_region ON orders_large;

-- Q14: Use EXPLAIN FORMAT=JSON for detailed output (MySQL 5.6+)
-- EXPLAIN FORMAT=JSON SELECT * FROM orders_large WHERE customer_id = 1;

-- Q15: Covering index — index contains all needed columns (no table lookup)
CREATE INDEX idx_covering ON orders_large(customer_id, status, total);

-- This query can be answered entirely from the index (very fast)
EXPLAIN SELECT customer_id, status, total 
FROM orders_large 
WHERE customer_id = 100;
-- Extra: "Using index" — means no table row lookup needed!
