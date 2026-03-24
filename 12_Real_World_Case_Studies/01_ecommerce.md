# 01. Real-World Case Study — E-Commerce Database

## Scenario
You're a data analyst at an online store. The database has customers, products, orders, and reviews. Your job is to answer business questions using SQL.

## Database Schema

```sql
-- customers: people who shop on the platform
-- products: items for sale
-- orders: purchase transactions
-- order_items: individual items within an order
-- reviews: customer product reviews
```

## Business Questions & SQL Solutions

### 1. Who are our top 5 customers by total spending?
```sql
SELECT 
    c.name,
    c.email,
    COUNT(DISTINCT o.id) AS total_orders,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o      ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC
LIMIT 5;
```

### 2. What are our best-selling products this month?
```sql
SELECT 
    p.name,
    p.category,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON p.id = oi.product_id
JOIN orders o       ON oi.order_id = o.id
WHERE o.order_date >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
  AND o.status != 'cancelled'
GROUP BY p.id, p.name, p.category
ORDER BY units_sold DESC
LIMIT 10;
```

### 3. What is the monthly revenue trend?
```sql
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    COUNT(DISTINCT o.id) AS orders,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;
```

### 4. Which products have low stock and high demand?
```sql
SELECT 
    p.name,
    p.stock,
    COALESCE(SUM(oi.quantity), 0) AS total_ordered_last_30_days
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.id 
    AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
WHERE p.stock < 20
GROUP BY p.id, p.name, p.stock
ORDER BY total_ordered_last_30_days DESC;
```

### 5. What is the cart abandonment rate? (orders pending > 7 days)
```sql
SELECT 
    COUNT(*) AS abandoned_carts,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS abandonment_rate_pct
FROM orders
WHERE status = 'pending'
  AND created_at < DATE_SUB(CURRENT_DATE, INTERVAL 7 DAY);
```

### 6. Average order value by customer city
```sql
SELECT 
    c.city,
    COUNT(DISTINCT o.id) AS total_orders,
    ROUND(AVG(o.total), 2) AS avg_order_value
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.status = 'delivered'
GROUP BY c.city
ORDER BY avg_order_value DESC;
```

### 7. Products with highest return/cancellation rate
```sql
SELECT 
    p.name,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) AS cancellations,
    ROUND(100.0 * SUM(CASE WHEN o.status = 'cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_rate_pct
FROM products p
JOIN order_items oi ON p.id = oi.product_id
JOIN orders o ON oi.order_id = o.id
GROUP BY p.id, p.name
HAVING total_orders >= 5
ORDER BY cancel_rate_pct DESC;
```

---
> Next: [02 - Employee Management](./02_employee_management.md)
