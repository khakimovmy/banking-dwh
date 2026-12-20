-- 20/12/2026 12:50
SELECT
	t.transaction_id,
	COUNT(r.rate_id) AS matching_rates
FROM staging.transactions t
LEFT JOIN raw.exchange_rates r
	ON t.currency = r.currency
	AND t.transaction_date::DATE = r.rate_date
	AND r.base_currency = 'UZS'
	AND r.rate > 0
GROUP BY t.transaction_id
HAVING COUNT(r.rate_id) <> 1;

-- 3. Загрузка Fact Table
INSERT INTO dwh.fact_transactions (
    transaction_id,
    customer_key,
    account_key,
    currency_key,
    date_key,
    amount,
    exchange_rate,
    amount_uzs,
    transaction_type,
    transaction_date,
    status
)
SELECT
    t.transaction_id,
    dc.customer_key,
    da.account_key,
    cur.currency_key,
    dd.date_key,
    t.amount,
    r.rate,
    ROUND(t.amount * r.rate, 2),
    t.transaction_type,
    t.transaction_date,
    t.status
FROM staging.transactions t
JOIN staging.accounts a
    ON t.account_id = a.account_id
JOIN dwh.dim_customer dc
    ON a.customer_id = dc.customer_id
JOIN dwh.dim_account da
    ON t.account_id = da.account_id
JOIN dwh.dim_currency cur
    ON t.currency = cur.currency_code
JOIN dwh.dim_date dd
    ON t.transaction_date::DATE = dd.full_date
JOIN raw.exchange_rates r
    ON t.currency = r.currency
    AND t.transaction_date::DATE = r.rate_date
    AND r.base_currency = 'UZS'
    AND r.rate > 0;


SELECT COUNT(*)
fROM dwh.fact_transactions;

SELECT *
FROM dwh.fact_transactions
WHERE amount_uzs <> ROUND(amount * exchange_rate, 2);

SELECT transaction_id
FROM staging.transactions

EXCEPT

SELECT transaction_id
FROM dwh.fact_transactions;