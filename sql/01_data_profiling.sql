-- Количество записей
SELECT 'customers' AS table_name, COUNT(*) AS row_count
FROM source.customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM source.accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM source.transactions
UNION ALL
SELECT 'exchange_rates', COUNT(*) FROM source.exchange_rates;

-- Completeness
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(full_name) AS missing_names,
    COUNT(*) - COUNT(birth_date) AS missing_birth_dates,
    COUNT(*) - COUNT(country) AS missing_countries
FROM source.customers;

-- Uniqueness
SELECT transaction_id, COUNT(*)
FROM source.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- Validity
SELECT *
FROM source.transactions
WHERE amount <= 0
    OR amount IS NULL
    OR currency NOT IN ('UZS', 'USD', 'EUR')
    OR currency IS NULL;

-- Consistency
SELECT
    t.transaction_id,
    t.currency AS transaction_currency,
    a.currency AS account_currency
FROM source.transactions t
JOIN source.accounts a
    ON t.account_id = a.account_id
WHERE t.currency IS DISTINCT FROM a.currency;

-- Статистическое профилирование
SELECT
    currency,
    COUNT(*) AS total_transactions,
    MIN(amount) AS min_amount,
    MAX(amount) AS max_amount,
    ROUND(AVG(amount), 2) AS avg_amount,
    ROUND(STDDEV(amount), 2) AS std_deviation
FROM source.transactions
GROUP BY currency;