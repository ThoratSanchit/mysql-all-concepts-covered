# 03. Real-World Case Study — Banking System

## Scenario
You're a data analyst at a bank. The database tracks accounts, transactions, loans, and customers.

## Database Schema

```sql
CREATE TABLE bank_customers (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) UNIQUE,
    phone      VARCHAR(20),
    city       VARCHAR(50),
    joined_at  DATE DEFAULT CURRENT_DATE
);

CREATE TABLE accounts (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    customer_id  INT NOT NULL,
    account_type ENUM('savings', 'checking', 'fixed_deposit') NOT NULL,
    balance      DECIMAL(15,2) DEFAULT 0 CHECK (balance >= 0),
    opened_at    DATE DEFAULT CURRENT_DATE,
    is_active    BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (customer_id) REFERENCES bank_customers(id)
);

CREATE TABLE transactions (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    account_id  INT NOT NULL,
    type        ENUM('deposit', 'withdrawal', 'transfer') NOT NULL,
    amount      DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    description VARCHAR(200),
    txn_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(id)
);

CREATE TABLE loans (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    customer_id  INT NOT NULL,
    loan_type    ENUM('home', 'car', 'personal', 'education') NOT NULL,
    principal    DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    start_date   DATE NOT NULL,
    end_date     DATE NOT NULL,
    status       ENUM('active', 'paid', 'defaulted') DEFAULT 'active',
    FOREIGN KEY (customer_id) REFERENCES bank_customers(id)
);
```

## Business Questions & SQL Solutions

### 1. Find customers with total balance across all accounts
```sql
SELECT 
    c.name,
    c.city,
    COUNT(a.id) AS account_count,
    SUM(a.balance) AS total_balance
FROM bank_customers c
JOIN accounts a ON c.id = a.customer_id
WHERE a.is_active = TRUE
GROUP BY c.id, c.name, c.city
ORDER BY total_balance DESC;
```

### 2. Monthly transaction volume and value
```sql
SELECT 
    DATE_FORMAT(txn_date, '%Y-%m') AS month,
    type,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY DATE_FORMAT(txn_date, '%Y-%m'), type
ORDER BY month, type;
```

### 3. Find accounts with suspicious activity (>5 withdrawals in one day)
```sql
SELECT 
    account_id,
    DATE(txn_date) AS txn_day,
    COUNT(*) AS withdrawal_count,
    SUM(amount) AS total_withdrawn
FROM transactions
WHERE type = 'withdrawal'
GROUP BY account_id, DATE(txn_date)
HAVING withdrawal_count > 5
ORDER BY withdrawal_count DESC;
```

### 4. Customers with both a loan AND a savings account
```sql
SELECT DISTINCT c.name, c.email
FROM bank_customers c
WHERE c.id IN (SELECT customer_id FROM loans WHERE status = 'active')
  AND c.id IN (SELECT customer_id FROM accounts WHERE account_type = 'savings' AND is_active = TRUE);
```

### 5. Calculate total interest earned on active loans
```sql
SELECT 
    loan_type,
    COUNT(*) AS loan_count,
    SUM(principal) AS total_principal,
    ROUND(SUM(principal * interest_rate / 100 * DATEDIFF(end_date, start_date) / 365), 2) AS estimated_interest
FROM loans
WHERE status = 'active'
GROUP BY loan_type
ORDER BY estimated_interest DESC;
```

### 6. Find dormant accounts (no transactions in 6 months)
```sql
SELECT 
    a.id AS account_id,
    c.name,
    a.account_type,
    a.balance,
    MAX(t.txn_date) AS last_transaction
FROM accounts a
JOIN bank_customers c ON a.customer_id = c.id
LEFT JOIN transactions t ON a.id = t.account_id
WHERE a.is_active = TRUE
GROUP BY a.id, c.name, a.account_type, a.balance
HAVING last_transaction < DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
    OR last_transaction IS NULL
ORDER BY last_transaction;
```

### 7. Running balance for an account (transaction history)
```sql
SELECT 
    txn_date,
    type,
    amount,
    description,
    SUM(CASE WHEN type = 'deposit' THEN amount ELSE -amount END)
        OVER (ORDER BY txn_date ROWS UNBOUNDED PRECEDING) AS running_balance
FROM transactions
WHERE account_id = 1
ORDER BY txn_date;
```

---
> Next: [Practice Queries](./practice.sql)
