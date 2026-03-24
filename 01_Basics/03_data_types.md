# 03. SQL Data Types

## Why Data Types Matter
Every column in a table must have a data type. It tells the database:
- What kind of data to store
- How much space to allocate
- What operations are allowed

## Common Data Types

### 1. Numeric Types
| Type | Description | Example |
|------|-------------|---------|
| INT / INTEGER | Whole numbers | 1, 100, -50 |
| BIGINT | Large whole numbers | 9999999999 |
| DECIMAL(p,s) | Exact decimal | 99.99 (price) |
| FLOAT / DOUBLE | Approximate decimal | 3.14159 |

```sql
price DECIMAL(10, 2)   -- up to 10 digits, 2 after decimal point
quantity INT
rating FLOAT
```

### 2. String / Text Types
| Type | Description | Example |
|------|-------------|---------|
| CHAR(n) | Fixed-length string | CHAR(2) for state codes: 'NY' |
| VARCHAR(n) | Variable-length string | VARCHAR(100) for names |
| TEXT | Long text | Blog post content |

```sql
name VARCHAR(100)
country_code CHAR(2)
description TEXT
```

### 3. Date & Time Types
| Type | Description | Example |
|------|-------------|---------|
| DATE | Date only | '2024-01-15' |
| TIME | Time only | '14:30:00' |
| DATETIME | Date and time | '2024-01-15 14:30:00' |
| TIMESTAMP | Date/time with timezone | Auto-updated on insert |

```sql
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
birth_date DATE
login_time DATETIME
```

### 4. Boolean
```sql
is_active BOOLEAN DEFAULT TRUE
is_verified TINYINT(1)   -- MySQL uses this
```

### 5. Other Types
| Type | Description |
|------|-------------|
| ENUM | One value from a list |
| JSON | JSON data (MySQL 5.7+, PostgreSQL) |
| BLOB | Binary data (images, files) |

```sql
status ENUM('active', 'inactive', 'pending')
metadata JSON
profile_picture BLOB
```

## Real-World Table Example
```sql
CREATE TABLE products (
    id          INT,
    name        VARCHAR(200),
    description TEXT,
    price       DECIMAL(10, 2),
    stock       INT,
    is_available BOOLEAN,
    created_at  TIMESTAMP,
    category    ENUM('electronics', 'clothing', 'food')
);
```

## Choosing the Right Type
- Use `VARCHAR` over `CHAR` unless length is always fixed (like country codes)
- Use `DECIMAL` for money — never `FLOAT` (floating point errors!)
- Use `TIMESTAMP` for audit fields (created_at, updated_at)
- Use the smallest type that fits your data to save space

---
> Next: [04 - Constraints](./04_constraints.md)
