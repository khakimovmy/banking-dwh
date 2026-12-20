-- 1. Загрузка dim_customer
INSERT INTO dwh.dim_customer (
    customer_id,
    full_name,
    birth_date,
    country,
    created_at,
    is_complete
)
SELECT
	customer_id,
	full_name,
	birth_date,
	country,
	created_at,
	is_complete
FROM staging.customers;

-- 2. Загрузка dim_account
INSERT INTO dwh.dim_account (
	account_id,
	currency,
	status,
	opened_at
)
SELECT
	account_id,
	currency,
	status,
	opened_at
FROM staging.accounts;

-- 3. Загрузка dim_currency
INSERT INTO dwh.dim_currency (
	currency_code,
	currency_name
)
SELECT DISTINCT
	currency,
	CASE currency
		WHEN 'UZS' THEN 'Uzbekistan Som'
		WHEN 'USD' THEN 'US Dollar'
		WHEN 'EUR' THEN 'Euro'
	END
FROM raw.exchange_rates
WHERE currency IN ('UZS', 'USD', 'EUR');

-- 4. Загрузка dim_date
INSERT INTO dwh.dim_date (
    date_key,
    full_date,
    day,
    month,
    quarter,
    year,
    day_of_week,
    is_weekend
)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT,
    d::DATE,
    EXTRACT(DAY FROM d)::INT,
    EXTRACT(MONTH FROM d)::INT,
    EXTRACT(QUARTER FROM d)::INT,
    EXTRACT(YEAR FROM d)::INT,
    EXTRACT(ISODOW FROM d)::INT,
    EXTRACT(ISODOW FROM d) IN (6, 7)
FROM GENERATE_SERIES(
    TIMESTAMP '2025-12-19',
    TIMESTAMP '2026-12-18',
    INTERVAL '1 day'
) AS dates(d);