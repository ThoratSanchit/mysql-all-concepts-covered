# 04. SQL Constraints

## What are Constraints?
Constraints are rules applied to columns to ensure data accuracy and integrity. They prevent bad data from entering your database.

## 1. PRIMARY KEY
- Uniquely identifies each row in a table
- Cannot be NULL
- Only one PRIMARY KEY per table

```sql
CREATE TABLE users (
    id INT PRIMARY KEY,
    name VARCHAR(100)
);

-- Or define at the end (useful for composite keys)
CREATE TABLE order_items (
    order_id INT,
    product_id INT,
    PRIMARY KEY (order_id, product_id)
);
```

Real-world: Every user has a unique `id`. No two users share the same ID.

## 2. FOREIGN KEY
- Links two tables together
- Value must exist in the referenced table (referential integrity)

```sql
CREATE TABLE orders (
    id INT PRIMARY KEY,
    user_id INT,
    total DECIMAL(10,2),
    FOREIGN KEY (user_id) REFERENCES users(id)
);
```

Real-world: An order must belong to an existing user. You can't create an order for a user that doesn't exist.

## 3. UNIQUE
- All values in the column must be different
- Unlike PRIMARY KEY, a table can have multiple UNIQUE columns
- Can be NULL (unless combined with NOT NULL)

```sql
CREATE TABLE users (
    id INT PRIMARY KEY,
    email VARCHAR(100) UNIQUE,
    username VARCHAR(50) UNIQUE
);
```

Real-world: Two users can't register with the same email address.

## 4. NOT NULL
- Column must always have a value
- Prevents empty/missing data

```sql
CREATE TABLE employees (
    id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100)        -- this CAN be null
);
```

Real-world: Every employee must have a first and last name.

## 5. DEFAULT
- Sets a default value when no value is provided

```sql
CREATE TABLE orders (
    id INT PRIMARY KEY,
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    quantity INT DEFAULT 1
);
```

Real-world: New orders automatically get status 'pending' without you specifying it.

## 6. CHECK
- Ensures values meet a specific condition

```sql
CREATE TABLE products (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) CHECK (price > 0),
    discount INT CHECK (discount >= 0 AND discount <= 100)
);
```

Real-world: Product price must be positive. Discount must be between 0 and 100.

## Complete Example — All Constraints Together

```sql
CREATE TABLE employees (
    id          INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    salary      DECIMAL(10,2) CHECK (salary > 0),
    department_id INT,
    hire_date   DATE DEFAULT CURRENT_DATE,
    is_active   BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);
```

## Adding Constraints to Existing Tables

```sql
-- Add NOT NULL
ALTER TABLE users MODIFY email VARCHAR(100) NOT NULL;

-- Add UNIQUE
ALTER TABLE users ADD CONSTRAINT uq_email UNIQUE (email);

-- Add FOREIGN KEY
ALTER TABLE orders ADD CONSTRAINT fk_user
    FOREIGN KEY (user_id) REFERENCES users(id);

-- Add CHECK
ALTER TABLE products ADD CONSTRAINT chk_price CHECK (price > 0);
```

---
> Next: [Practice Queries](./practice.sql)
