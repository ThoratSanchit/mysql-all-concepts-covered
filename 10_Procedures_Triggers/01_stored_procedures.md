# 01. Stored Procedures and Functions

## What is a Stored Procedure?
A stored procedure is a saved block of SQL code that you can execute by name. Think of it as a function in programming — write once, call many times.

## Why Use Stored Procedures?
- Reuse complex logic without rewriting it
- Reduce network traffic (one call instead of many queries)
- Centralize business logic in the database
- Improve security (grant EXECUTE permission, not table access)

---

## Creating a Stored Procedure

### Syntax (MySQL)
```sql
DELIMITER $$

CREATE PROCEDURE procedure_name(
    IN  param1 datatype,
    OUT param2 datatype,
    INOUT param3 datatype
)
BEGIN
    -- SQL statements
END$$

DELIMITER ;
```

### Parameter Types
| Type | Direction | Description |
|------|-----------|-------------|
| IN | Input only | Value passed in, not returned |
| OUT | Output only | Value returned to caller |
| INOUT | Both | Value passed in AND returned |

---

## Example 1: Simple Procedure — Get Customer Orders
```sql
DELIMITER $$

CREATE PROCEDURE GetCustomerOrders(IN cust_id INT)
BEGIN
    SELECT o.id, p.name AS product, o.quantity, o.total, o.status
    FROM orders o
    JOIN products p ON o.product_id = p.id
    WHERE o.customer_id = cust_id
    ORDER BY o.order_date DESC;
END$$

DELIMITER ;

-- Call it:
CALL GetCustomerOrders(1);
CALL GetCustomerOrders(5);
```

---

## Example 2: Procedure with OUT parameter
```sql
DELIMITER $$

CREATE PROCEDURE GetOrderCount(IN cust_id INT, OUT total_orders INT)
BEGIN
    SELECT COUNT(*) INTO total_orders
    FROM orders
    WHERE customer_id = cust_id;
END$$

DELIMITER ;

-- Call it:
CALL GetOrderCount(1, @count);
SELECT @count AS order_count;
```

---

## Example 3: Procedure with logic (IF/ELSE)
```sql
DELIMITER $$

CREATE PROCEDURE ApplyDiscount(IN product_id INT, IN discount_pct DECIMAL(5,2))
BEGIN
    IF discount_pct < 0 OR discount_pct > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount must be between 0 and 100';
    ELSE
        UPDATE products
        SET price = ROUND(price * (1 - discount_pct / 100), 2)
        WHERE id = product_id;
        
        SELECT CONCAT('Discount applied to product ', product_id) AS result;
    END IF;
END$$

DELIMITER ;

CALL ApplyDiscount(1, 10);   -- 10% discount
CALL ApplyDiscount(2, 150);  -- Error: invalid discount
```

---

## Functions vs Stored Procedures

| Feature | Function | Stored Procedure |
|---------|----------|-----------------|
| Returns | Single value | Result set or OUT params |
| Used in | SELECT, WHERE | CALL statement |
| Transaction control | No | Yes |
| Purpose | Calculation | Business logic |

## Creating a Function
```sql
DELIMITER $$

CREATE FUNCTION CalculateTax(price DECIMAL(10,2), tax_rate DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN ROUND(price * tax_rate / 100, 2);
END$$

DELIMITER ;

-- Use in a query:
SELECT name, price, CalculateTax(price, 8.5) AS tax FROM products;
```

---

## Drop a Procedure or Function
```sql
DROP PROCEDURE IF EXISTS GetCustomerOrders;
DROP FUNCTION IF EXISTS CalculateTax;
```

---
> Next: [02 - Triggers](./02_triggers.md)
