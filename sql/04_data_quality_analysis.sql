-- Пропущенные значения - Completeness
SELECT *
FROM raw.customers
WHERE full_name IS NULL
    OR TRIM(full_name) = '';

-- Некорректные суммы - Validity
SELECT *
FROM raw.transactions
WHERE amount <= 0
    OR amount IS NULL;

-- Некорректные валюты - Validity
SELECT *
FROM raw.transactions
WHERE currency NOT IN ('UZS', 'USD', 'EUR')
    OR currency IS NULL;

-- Нарушение связей - Referential Integrity
SELECt t.*
FROM raw.transactions t
LEFT JOIN raw.accounts a
    ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

-- Дубликаты - Uniqueness
SELECT
    transaction_id,
    COUNT(*) AS occurrences
FROM raw.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) - COUNT(DISTINCT transaction_id)
    AS duplicate_count
FROM raw.transactions;


-- Root Cause Analysis (RCA)
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT transaction_id) AS unique_ids,
	COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicates
FROM raw.transactions