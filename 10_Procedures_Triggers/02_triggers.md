# 02. Triggers

## What is a Trigger?
A trigger is SQL code that automatically runs when a specific event happens on a table (INSERT, UPDATE, or DELETE).

Think of it as: "When X happens to this table, automatically do Y."

## When to Use Triggers
- Audit logging (track who changed what)
- Enforcing business rules
- Automatically updating related data
- Preventing invalid operations

---

## Trigger Syntax (MySQL)
```sql
CREATE TRIGGER trigger_name
{BEFORE | AFTER} {INSERT | UPDATE | DELETE}
ON table_name
FOR EACH ROW
BEGIN
    -- trigger body
    -- use NEW.column for new values
    -- use OLD.column for old values
END;
```

| Keyword | Available In |
|---------|-------------|
| NEW | INSERT, UPDATE |
| OLD | UPDATE, DELETE |

---

## Example 1: Audit Log Trigger
Automatically log every change to the employees table:

```sql
CREATE TABLE employee_audit (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT,
    action      VARCHAR(10),
    old_salary  DECIMAL(10,2),
    new_salary  DECIMAL(10,2),
    changed_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by  VARCHAR(100)
);

DELIMITER $$

CREATE TRIGGER trg_employee_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary != NEW.salary THEN
        INSERT INTO employee_audit (employee_id, action, old_salary, new_salary, changed_by)
        VALUES (OLD.id, 'UPDATE', OLD.salary, NEW.salary, USER());
    END IF;
END$$

DELIMITER ;

-- Test it:
UPDATE employees SET salary = 90000 WHERE id = 1;
SELECT * FROM employee_audit;
```

---

## Example 2: BEFORE INSERT — Validate Data
```sql
DELIMITER $$

CREATE TRIGGER trg_validate_order
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order total must be greater than 0';
    END IF;
END$$

DELIMITER ;

-- This will fail:
INSERT INTO orders (customer_id, total) VALUES (1, -50);
-- Error: Order total must be greater than 0
```

---

## Example 3: AFTER INSERT — Update Stock
```sql
DELIMITER $$

CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE id = NEW.product_id;
END$$

DELIMITER ;

-- When an order item is inserted, stock automatically decreases
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 5, 2, 450.00);
-- Product 5's stock is now reduced by 2
```

---

## Example 4: BEFORE DELETE — Prevent Deletion
```sql
DELIMITER $$

CREATE TRIGGER trg_prevent_active_customer_delete
BEFORE DELETE ON customers
FOR EACH ROW
BEGIN
    IF OLD.is_active = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete an active customer. Deactivate first.';
    END IF;
END$$

DELIMITER ;
```

---

## View and Drop Triggers
```sql
-- View all triggers
SHOW TRIGGERS;

-- View triggers for a specific table
SHOW TRIGGERS LIKE 'employees';

-- Drop a trigger
DROP TRIGGER IF EXISTS trg_employee_salary_update;
```

---
> Next: [Practice Queries](./practice.sql)
