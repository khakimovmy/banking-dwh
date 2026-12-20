-- =============================================
-- Banking DWH: Database Initialization
-- =============================================

-- STEP 1:
-- Execute separately while connected to postgres.

CREATE DATABASE banking_dwh;

-- STEP 2:
-- Reconnect to banking_dwh before executing
-- the remaining statements.

-- =============================================
-- Create Schemas
-- =============================================

CREATE SCHEMA IF NOT EXISTS source;
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dwh;
CREATE SCHEMA IF NOT EXISTS dq;

-- =============================================
-- Source: Customers
-- =============================================

CREATE TABLE IF NOT EXISTS source.customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(150),
    birth_date DATE,
    country VARCHAR(100),
    created_at TIMESTAMP
);

-- =============================================
-- Source: Accounts
-- =============================================

CREATE TABLE IF NOT EXISTS source.accounts (
    account_id INT PRIMARY KEY,
    customer_id INT REFERENCES source.customers(customer_id),
    currency VARCHAR(3),
    status VARCHAR(20),
    opened_at TIMESTAMP
);

-- =============================================
-- Source: Transactions
-- =============================================

CREATE TABLE IF NOT EXISTS source.transactions (
    transaction_id BIGINT PRIMARY KEY,
    account_id INT REFERENCES source.accounts(account_id),
    amount NUMERIC(18, 2),
    currency VARCHAR(3),
    transaction_type VARCHAR(30),
    transaction_date TIMESTAMP,
    status VARCHAR(20)
);

-- =============================================
-- Source: Exchange Rates
-- =============================================

CREATE TABLE IF NOT EXISTS source.exchange_rates (
    rate_id INT PRIMARY KEY,
    currency VARCHAR(3),
    base_currency VARCHAR(3),
    rate NUMERIC(18, 8),
    rate_date DATE
);