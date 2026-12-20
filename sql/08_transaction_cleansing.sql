CREATE TABLE staging.transactions_deduplicated AS
SELECT DISTINCT *
FROM raw.transactions;

SELECT COUNT(*)
FROM staging.transactions_deduplicated;

-- Data Validation - проверка качества
CREATE VIEW staging.transactions_validated AS
SELECT
	t.*,
	CASE
		WHEN t.amount IS NULL OR t.amount <= 0
			THEN 'DQ002: Invalid amount'

		WHEN t.currency IS NULL
			OR t.currency NOT IN ('UZS', 'USD', 'EUR')
				THEN 'DQ003: Invalid currency'

		WHEN a.account_id IS NULL
			THEN 'DQ004: Account not found'

		ELSE NULL
	END AS error_reason

FROM staging.transactions_deduplicated t
LEFT JOIN staging.accounts a
	ON t.account_id = a.account_id;

-- Quarantine - изоляция ошибок
CREATE TABLE dq.transactions_quarantine AS
SELECT
	*,
	NOW() AS quarantined_at
FROM staging.transactions_validated
WHERE error_reason IS NOT NULL;

-- Сохранение валидных транзакций
CREATE TABLE staging.transactions AS
SELECT
	transaction_id,
	account_id,
	amount,
	currency,
	transaction_type,
	transaction_date,
	status
FROM staging.transactions_validated
WHERE error_reason IS NULL;

-- Проверка результатов
SELECT error_reason, COUNT(*) AS total
FROM dq.transactions_quarantine
GROUP BY error_reason;

SELECT COUNT(*)
FROM staging.transactions;

-- Data Reconciliation
SELECT
	(SELECT COUNT(*) FROM raw.transactions)
		AS raw_count,

	(SELECT COUNT(*) FROM raw.transactions) -
	(SELECT COUNT(*) FROM staging.transactions_deduplicated)
		AS duplicates_removed,

	(SELECT COUNT(*) FROM dq.transactions_quarantine)
		AS quarantined_count,

	(SELECT COUNT(*) FROM staging.transactions)
		AS valid_count;
