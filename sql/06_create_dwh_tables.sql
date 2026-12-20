-- 1. Dimension Customer
CREATE TABLE dwh.dim_customer (
    customer_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    full_name VARCHAR(150),
    birth_date DATE,
    country(100),
    created_at TIMESTAMP,
    is_complete BOOLEAN NOT NULL
);

-- 2. Dimension Account
CREATE TABLE dwh.dim_account (
	account_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	account_id INT NOT NULL UNIQUE,
	currency VARCHAR(3) NOT NULL,
	status VARCHAR(20) NOT NULL,
	opened_at TIMESTAMP
);

-- 3. Dimension Currency
CREATE TABLE dwh.dim_currency (
	currency_key INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	currency_code VARCHAR(3) NOT NULL UNIQUE,
	currency_name VARCHAR(50) NOT NUll
);

-- 4. Dimension Date
CREATE TABLE dwh.dim_date (
	date_key INT PRIMARY KEY,
	full_date DATE NOT NULL UNIQUE,
	day INT NOT NULL,
	month INT NOT NULL,
	quarter INT NOT NULL,
	year INT NOT NULL,
	day_of_weak INT NOT NULL,
	is_weekend BOOLEAN NOT NULL
);

-- 5. Fact Transactions
CREATE TABLE dwh.fact_transactions (
	transaction_id BIGINT PRIMARY KEY,

	customer_key INT NOT NULL
		REFERENCES dwh.dim_customer(customer_key),

	account_key INT NOT NULL
		REFERENCES dwh.dim_account(account_key),

	currency_key INT NOT NULL
		REFERENCES dwh.dim_currency(currency_key),

	date_key INT NOT NULL
		REFERENCES dwh.dim_date(date_key),

	amount NUMERIC(18, 2) NOT NULL
		CHECK (amount > 0),

	exchange_rate NUMERIC(18, 8) NOT NULL
		CHECK (exchange_rate > 0),

	amount_uzs NUMERIC(24, 2) NOT NULL
		CHECK (amount_uzs > 0),

	transaction_type VARCHAR(30) NOT NULL,
	transaction_date TIMESTAMP NOT NULL,

	status VARCHAR(20) NOT NULL
		CHECK (status IN ('COMPLETED', 'FAILED', 'PENDING')),

	loaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
