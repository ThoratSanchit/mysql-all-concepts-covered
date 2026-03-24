-- ============================================================
-- 10_Procedures_Triggers — Practice Queries
-- Topics: Stored Procedures, Functions, Triggers
-- ============================================================

-- SETUP
CREATE TABLE products (
    id       INT PRIMARY KEY AUTO_INCREMENT,
    name     VARCHAR(100),
    price    DECIMAL(10,2),
    stock    INT DEFAULT 0,
    category VARCHAR(50)
);

CREATE TABLE customers (
    id        INT PRIMARY KEY AUTO_INCREMENT,
    name      VARCHAR(100),
    email     VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE orders (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    total       DECIMAL(10,2),
    status      VARCHAR(20) DEFAULT 'pending',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE price_history (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    old_price  DECIMAL(10,2),
    new_price  DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products VALUES (1,'Laptop',1200,10,'Electronics'),(2,'Phone',800,25,'Electronics'),(3,'Chair',350,5,'Furniture');
INSERT INTO customers VALUES (1,'Alice','alice@mail.com',TRUE),(2,'Bob','bob@mail.com',TRUE);

-- ------------------------------------------------------------
-- STORED PROCEDURES
-- ------------------------------------------------------------

-- Q1: Procedure to get all products in a category
DELIMITER $$
CREATE PROCEDURE GetProductsByCategory(IN cat VARCHAR(50))
BEGIN
    SELECT id, name, price, stock
    FROM products
    WHERE category = cat
    ORDER BY price;
END$$
DELIMITER ;

CALL GetProductsByCategory('Electronics');

-- Q2: Procedure to place an order (with stock check)
DELIMITER $$
CREATE PROCEDURE PlaceOrder(
    IN p_customer_id INT,
    IN p_product_id  INT,
    IN p_quantity    INT,
    OUT p_order_id   INT,
    OUT p_message    VARCHAR(200)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    
    -- Check stock
    SELECT stock, price INTO v_stock, v_price
    FROM products WHERE id = p_product_id;
    
    IF v_stock < p_quantity THEN
        SET p_message = 'Insufficient stock';
        SET p_order_id = -1;
    ELSE
        -- Create order
        INSERT INTO orders (customer_id, total)
        VALUES (p_customer_id, v_price * p_quantity);
        
        SET p_order_id = LAST_INSERT_ID();
        
        -- Reduce stock
        UPDATE products SET stock = stock - p_quantity WHERE id = p_product_id;
        
        SET p_message = CONCAT('Order placed successfully. Order ID: ', p_order_id);
    END IF;
END$$
DELIMITER ;

CALL PlaceOrder(1, 1, 2, @oid, @msg);
SELECT @oid AS order_id, @msg AS message;

-- Q3: Procedure to get customer order summary
DELIMITER $$
CREATE PROCEDURE CustomerSummary(IN cust_id INT)
BEGIN
    SELECT 
        c.name,
        COUNT(o.id) AS total_orders,
        COALESCE(SUM(o.total), 0) AS total_spent,
        COALESCE(MAX(o.created_at), 'No orders') AS last_order
    FROM customers c
    LEFT JOIN orders o ON c.id = o.customer_id
    WHERE c.id = cust_id
    GROUP BY c.id, c.name;
END$$
DELIMITER ;

CALL CustomerSummary(1);

-- ------------------------------------------------------------
-- FUNCTIONS
-- ------------------------------------------------------------

-- Q4: Function to calculate discounted price
DELIMITER $$
CREATE FUNCTION DiscountedPrice(original_price DECIMAL(10,2), discount_pct INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN ROUND(original_price * (1 - discount_pct / 100.0), 2);
END$$
DELIMITER ;

SELECT name, price, DiscountedPrice(price, 15) AS price_after_15pct_off
FROM products;

-- Q5: Function to classify product price tier
DELIMITER $$
CREATE FUNCTION PriceTier(price DECIMAL(10,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF price > 1000 THEN RETURN 'Premium';
    ELSEIF price > 200 THEN RETURN 'Mid-range';
    ELSE RETURN 'Budget';
    END IF;
END$$
DELIMITER ;

SELECT name, price, PriceTier(price) AS tier FROM products;

-- ------------------------------------------------------------
-- TRIGGERS
-- ------------------------------------------------------------

-- Q6: AFTER UPDATE trigger — log price changes
DELIMITER $$
CREATE TRIGGER trg_log_price_change
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.price != NEW.price THEN
        INSERT INTO price_history (product_id, old_price, new_price)
        VALUES (OLD.id, OLD.price, NEW.price);
    END IF;
END$$
DELIMITER ;

-- Test the trigger
UPDATE products SET price = 1099.99 WHERE id = 1;
SELECT * FROM price_history;

-- Q7: BEFORE INSERT trigger — ensure stock is not negative
DELIMITER $$
CREATE TRIGGER trg_validate_stock
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock cannot be negative';
    END IF;
END$$
DELIMITER ;

-- This should fail:
-- INSERT INTO products (name, price, stock) VALUES ('Test', 10, -5);

-- Q8: AFTER DELETE trigger — log deleted customers
CREATE TABLE deleted_customers_log (
    customer_id INT,
    name        VARCHAR(100),
    email       VARCHAR(100),
    deleted_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$
CREATE TRIGGER trg_log_customer_delete
AFTER DELETE ON customers
FOR EACH ROW
BEGIN
    INSERT INTO deleted_customers_log (customer_id, name, email)
    VALUES (OLD.id, OLD.name, OLD.email);
END$$
DELIMITER ;

DELETE FROM customers WHERE id = 2;
SELECT * FROM deleted_customers_log;
