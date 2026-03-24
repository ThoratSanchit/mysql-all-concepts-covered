# 02. ER Diagrams — Entity Relationship Diagrams

## What is an ER Diagram?
An ER Diagram visually represents the structure of a database — the entities (tables), their attributes (columns), and the relationships between them.

## Key Components

### Entity
A real-world object or concept that has data stored about it.
- Represented as a rectangle
- Examples: Customer, Product, Order, Employee

### Attribute
A property of an entity.
- Represented as an oval
- Examples: Customer has: id, name, email, city

### Relationship
How entities are connected to each other.
- Represented as a diamond
- Examples: Customer PLACES Order, Order CONTAINS Product

## Relationship Types (Cardinality)

| Type | Meaning | Example |
|------|---------|---------|
| One-to-One (1:1) | One record in A relates to one in B | Person ↔ Passport |
| One-to-Many (1:N) | One record in A relates to many in B | Customer → Orders |
| Many-to-Many (M:N) | Many in A relate to many in B | Students ↔ Courses |

---

## E-Commerce ER Diagram (Text Representation)

```
CUSTOMERS                    ORDERS                    PRODUCTS
---------                    ------                    --------
id (PK)                      id (PK)                   id (PK)
name                         customer_id (FK) ----+    name
email                        order_date            |    price
phone                        status                |    category
city                         total                 |    stock
                                                   |
                             ORDER_ITEMS           |
                             -----------           |
                             order_id (FK)         |
                             product_id (FK) ------+
                             quantity
                             unit_price
```

### Relationships:
- Customer (1) → Orders (N): One customer can have many orders
- Order (1) → Order_Items (N): One order can have many items
- Product (1) → Order_Items (N): One product can appear in many order items
- Orders ↔ Products is Many-to-Many, resolved via Order_Items junction table

---

## Employee Management ER Diagram

```
DEPARTMENTS                  EMPLOYEES
-----------                  ---------
id (PK)                      id (PK)
name                         name
location                     email
budget                       salary
                             department_id (FK) → DEPARTMENTS
                             manager_id (FK) → EMPLOYEES (self-ref)
                             hire_date
```

---

## SQL Implementation of ER Diagram

```sql
-- Implementing the e-commerce ER diagram

CREATE TABLE customers (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE NOT NULL,
    phone      VARCHAR(20),
    city       VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(200) NOT NULL,
    price       DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category    VARCHAR(50),
    stock       INT DEFAULT 0,
    description TEXT
);

CREATE TABLE orders (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status      ENUM('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
    total       DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE order_items (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    order_id   INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);
```

---

## Tips for Designing a Database
1. Identify all entities first
2. Define attributes for each entity
3. Identify relationships and cardinality
4. Resolve M:N relationships with junction tables
5. Apply normalization rules
6. Add constraints (PK, FK, NOT NULL, UNIQUE)

---
> Next: [Practice Queries](./practice.sql)
