CREATE DATABASE RETAIL_BANKING;
USE RETAIL_BANKING;

-- CREATE TABLE BRANCHES
CREATE TABLE branches (
    branch_id VARCHAR(10) PRIMARY KEY,
    branch_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(30),
    region VARCHAR(30),
    opening_date DATE,
    employee_count INT
);

-- CREATE TABLE CUSTOMERS
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    date_of_birth DATE,
    gender VARCHAR(20),
    city VARCHAR(50),
    state VARCHAR(30),
    customer_since DATE,
    kyc_status VARCHAR(20),
    segment VARCHAR(30),
    annual_income DECIMAL(12,2),
    credit_score INT,
    is_active VARCHAR(3)
);

-- CREATE TABLE ACCOUNTS
CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    branch_id VARCHAR(10),
    account_type VARCHAR(30),
    open_date DATE,
    close_date DATE,
    current_balance DECIMAL(15,2),
    interest_rate DECIMAL(5,2),
    overdraft_limit DECIMAL(12,2),
    status VARCHAR(20),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (branch_id)
    REFERENCES branches(branch_id)
);

-- CREATE TABLE LOANS
CREATE TABLE loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    branch_id VARCHAR(10),
    loan_type VARCHAR(30),
    principal_amount DECIMAL(15,2),
    interest_rate DECIMAL(5,2),
    tenure_months INT,
    disbursement_date DATE,
    maturity_date DATE,
    emi_amount DECIMAL(12,2),
    outstanding_balance DECIMAL(15,2),
    loan_status VARCHAR(30),
    purpose VARCHAR(50),

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (branch_id)
    REFERENCES branches(branch_id)
);

-- CREATE TABLE LOAN PAYMENTS
CREATE TABLE loan_payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    loan_id VARCHAR(20),
    payment_date DATE,
    scheduled_amount DECIMAL(12,2),
    paid_amount DECIMAL(12,2),
    principal_paid DECIMAL(12,2),
    interest_paid DECIMAL(12,2),
    penalty DECIMAL(12,2),
    days_late INT,
    payment_method VARCHAR(30),
    status VARCHAR(20),

    FOREIGN KEY (loan_id)
    REFERENCES loans(loan_id)
);

-- CREATE TABLE CARDS
CREATE TABLE cards (
    card_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20),
    card_type VARCHAR(20),
    issue_date DATE,
    expiry_date DATE,
    credit_limit DECIMAL(12,2),
    outstanding_balance DECIMAL(12,2),
    reward_points INT,
    is_active VARCHAR(3),
    network VARCHAR(20),

    FOREIGN KEY (account_id)
    REFERENCES accounts(account_id)
);

-- CREATE TABLE TRANSACTIONS
CREATE TABLE transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20),
    transaction_date DATE,
    transaction_time TIME,
    transaction_type VARCHAR(30),
    amount DECIMAL(15,2),
    channel VARCHAR(30),
    description VARCHAR(50),
    balance_after DECIMAL(15,2),
    status VARCHAR(20),

    FOREIGN KEY (account_id)
    REFERENCES accounts(account_id)
);

SHOW TABLES;

SELECT * FROM CUSTOMERS;

SELECT * FROM ACCOUNTS;

SELECT * FROM BRANCHES;

SELECT * FROM LOANS;

SELECT * FROM LOAN_PAYMENTS;

SELECT * FROM CARDS;

SELECT * FROM TRANSACTIONS;

-- VERIFY THE NO OF RECORDS
SELECT COUNT(*) FROM customers;

SELECT COUNT(*) FROM accounts;

SELECT COUNT(*) FROM branches;

SELECT COUNT(*) FROM loans;

SELECT COUNT(*) FROM loan_payments;

SELECT COUNT(*) FROM cards;

SELECT COUNT(*) FROM transactions;

-- BASIC ANALYTICS/ DATA EXPLORATION
-- 1 What is the total number of customers?
SELECT COUNT(*) AS total_customers FROM customers;
-- 2 What is the total number of accounts?
SELECT COUNT(*) AS total_accounts FROM accounts;
-- 3 What are the different account types available?
SELECT distinct account_type FROM accounts;
-- 4 How many customers are currently active?
SELECT COUNT(*) AS active_scustomers FROM customers WHERE is_active = "YES";
-- 5 What are the different transaction types available?
SELECT DISTINCT transaction_type FROM transactions;
-- 6 What is the total amount of completed transactions?
SELECT SUM(AMOUNT) AS TOTAL_TRANSACTION_AMOUNT FROM TRANSACTIONS WHERE status = 'Completed';
-- 7 What are the different loan types available?
SELECT DISTINCT LOAN_TYPE FROM LOANS;
-- 8 What is the total number of loans?
SELECT COUNT(*) AS TOTAL_LOANS FROM LOANS;
-- 9 What are the different card types available?
SELECT DISTINCT CARD_TYPE FROM CARDS;
-- 10 What is the total outstanding loan balance?
SELECT SUM(OUTSTANDING_BALANCE) AS TOTL_OUTSTANDING_LOAN_BALANCE FROM LOANS;

-- 4 - OBJECTIVE-BASED ANALYSIS
-- 4.1 Understand Patient and Appointment Demand
-- Compare customers across different segments.
SELECT
    segment,
    COUNT(*) AS total_customers
FROM customers
GROUP BY segment
ORDER BY total_customers DESC;

-- Look at customer demographics.
SELECT gender, COUNT(*) AS total_customers
FROM customers
GROUP BY gender;

-- Compare customers across cities and states.
SELECT city, state, COUNT(*) AS total_customers
FROM customers
GROUP BY city, state
ORDER BY total_customers DESC;

-- Examine income and credit-score differences.
SELECT segment,
AVG(annual_income) AS avg_income,
AVG(credit_score) AS avg_credit_score
FROM customers
GROUP BY segment;

-- Look at customer activity and KYC status.
SELECT kYC_status, is_active, COUNT(*) AS total_customers
FROM customers
GROUP BY kyc_status, is_active;

-- Understand customer tenure with the bank.
SELECT YEAR(customer_since) AS join_year,
COUNT(*) AS total_customers
FROM customers
GROUP BY join_year
ORDER BY join_year DESC;

-- 4.2 Understand Account Usage and Branch Activity
-- Compare different account types.
SELECT
    account_type,
    COUNT(*) AS total_accounts
FROM accounts
GROUP BY account_type;
-- Compare account activity across customers.
SELECT CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
COUNT(a.account_id) AS total_accounts
FROM customers c
JOIN accounts a
ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_accounts DESC;
-- Examine account balances.
SELECT
    avg(current_balance) AS average_balance
FROM accounts;
-- Compare account activity across branches.
SELECT
    b.branch_name,
    COUNT(a.account_id) AS total_accounts
FROM branches b
JOIN accounts a
ON b.branch_id = a.branch_id
GROUP BY b.branch_name
ORDER BY total_accounts DESC;
-- Look at interest rates across account types.
SELECT account_type,
    SUM(current_balance) AS total_balance
FROM accounts
GROUP BY account_type;
-- Identify differences between active and closed accounts.
SELECT
    status,
    COUNT(*) AS total_accounts
FROM accounts
GROUP BY status;

-- 4.3 Analyze Transaction Patterns
-- Compare different transaction types.
SELECT
    transaction_type,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY transaction_type
ORDER BY total_transactions DESC;
-- Compare transactions across different channels.
SELECT
    channel,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY channel
ORDER BY total_transactions DESC;
-- Examine transaction amounts.
SELECT
    SUM(amount) AS total_amount
FROM transactions
WHERE status = 'Completed'
ORDER BY total_amount DESC;
-- Look at common transaction descriptions.
SELECT
    description,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY description
ORDER BY total_transactions DESC;
-- Examine transaction activity over time.
SELECT
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY month
ORDER BY month;
-- Compare transaction activity across accounts or customer groups.
SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY transaction_type
ORDER BY total_transactions DESC;
-- Look at how transaction activity affects account balances.
SELECT
    transaction_type,
    AVG(amount) AS avg_amount,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY transaction_type;

-- 4.4 Evaluate Loan Performance and Repayment Behaviour
-- Compare different loan types.
SELECT
    loan_type,
    COUNT(*) AS total_loans
FROM loans
GROUP BY loan_type
ORDER BY total_loans DESC;
-- Compare loans based on their purpose.
SELECT
    purpose,
    COUNT(*) AS total_loans
FROM loans
GROUP BY purpose
ORDER BY total_loans DESC;
-- Examine loan amounts and outstanding balances.
SELECT
    loan_type,
    SUM(outstanding_balance) AS total_outstanding
FROM loans
GROUP BY loan_type;
-- Compare loan statuses.
SELECT
    loan_status,
    COUNT(*) AS total_loans
FROM loans
GROUP BY loan_status;
-- Identify loans with repayment delays.
SELECT
    loan_id,
    COUNT(*) AS delayed_payments,
    MAX(days_late) AS maximum_delay
FROM loan_payments
WHERE days_late > 0
GROUP BY loan_id
ORDER BY maximum_delay DESC;
-- Examine penalties and late payments.
SELECT
    SUM(penalty) AS total_penalties
FROM loan_payments;
-- Compare repayment behaviour across loan types or branches.
SELECT
    l.loan_type,
    COUNT(lp.payment_id) AS total_payments,
    SUM(lp.paid_amount) AS total_paid,
    SUM(lp.penalty) AS total_penalty,
    AVG(lp.days_late) AS average_delay
FROM loans l
JOIN loan_payments lp
ON l.loan_id = lp.loan_id
GROUP BY l.loan_type;
-- Look at payment methods used by customers.
SELECT
    lp.payment_method,
    COUNT(*) AS total_payments,
    SUM(lp.paid_amount) AS total_paid
FROM loan_payments lp
GROUP BY lp.payment_method
ORDER BY total_payments DESC;

-- 4.5 Understand Card Usage and Product Engagement
-- Compare different card types.
SELECT
    card_type,
    COUNT(*) AS total_cards
FROM cards
GROUP BY card_type;
-- Examine credit limits and outstanding balances.
SELECT
    card_type,
    AVG(credit_limit) AS average_credit_limit,
    MAX(credit_limit) AS maximum_credit_limit, 
    SUM(outstanding_balance) AS total_outstanding
FROM cards
GROUP BY card_type;
-- Compare active and inactive cards.
SELECT
    is_active,
    COUNT(*) AS total_cards
FROM cards
GROUP BY is_active;
-- Examine reward points.
SELECT
    card_type,
    SUM(reward_points) AS total_reward_points
FROM cards
GROUP BY card_type;
-- Compare card usage across accounts and networks.
SELECT
    network,
    COUNT(*) AS total_cards
FROM cards
GROUP BY network;
-- Identify customers using multiple banking products.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COUNT(DISTINCT cd.card_id) AS total_cards,
    COUNT(DISTINCT l.loan_id) AS total_loans
FROM customers c
LEFT JOIN accounts a
ON c.customer_id = a.customer_id
LEFT JOIN cards cd
ON a.account_id = cd.account_id
LEFT JOIN loans l
ON c.customer_id = l.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING
    COUNT(DISTINCT a.account_id) > 0
    AND COUNT(DISTINCT cd.card_id) > 0
    AND COUNT(DISTINCT l.loan_id) > 0;
-- Look at relationships between cards, accounts, and loans.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    a.account_id,
    a.account_type,
    ca.card_id,
    ca.card_type,
    l.loan_id,
    l.loan_type
FROM customers c
LEFT JOIN accounts a
    ON c.customer_id = a.customer_id
LEFT JOIN cards ca
    ON a.account_id = ca.account_id
LEFT JOIN loans l
    ON c.customer_id = l.customer_id;