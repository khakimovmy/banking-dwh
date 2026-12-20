-- Root Cause Analysis (RCA)
SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT transaction_id) AS unique_ids,
	COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicates
FROM raw.transactions

SELECT COUNT(*)
FROM source.transactions
WHERE transaction_id BETWEEN 181 AND 380;

SELECT occurrences, COUNT(*) AS number_of_ids
FROM (
	SELECT transaction_id, COUNT(*) AS occurrences
	FROM raw.transactions
	GROUP BY transaction_id
) AS t
GROUP BY occurrences
ORDER BY occurrences;