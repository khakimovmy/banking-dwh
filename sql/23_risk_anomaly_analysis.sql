WITH threshold AS (
    SELECT
        PERCENTILE_CONT(0.99) WITHIN GROUP (
            ORDER BY amount_uzs
        ) AS p99
    FROM dwh.fact_transactions
    WHERE status = 'COMPLETED'
)
SELECT
    f.transaction_id,
    c.customer_id,
    f.transaction_type,
    f.transaction_date,
    f.amount_uzs,
    ROUND(t.p99::NUMERIC, 2) AS threshold_uzs,
    'HIGH_VALUE' AS risk_flag
FROM dwh.fact_transactions f
JOIN dwh.dim_customer c
    ON f.customer_key = c.customer_key
CROSS JOIN threshold t
WHERE f.status = 'COMPLETED'
    AND f.amount_uzs > t.p99
ORDER BY f.amount_uzs DESC;

SELECT
    a.account_id,
    f.transaction_date::DATE AS transaction_day,
    COUNT(*) AS transaction_count,
    SUM(f.amount_uzs) AS total_amount_uzs,
    'HIGH_FREQUENCY' AS risk_flag
FROM dwh.fact_transactions f
JOIN dwh.dim_account a
    ON f.account_key = a.account_key
WHERE f.status = 'COMPLETED'
GROUP BY a.account_id, f.transaction_date::DATE
HAVING COUNT(*) >= 5
ORDER BY transaction_count DESC;

SELECT
    a.account_id,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE f.status = 'FAILED'
    ) AS failed_transactions,
    ROUND(
        COUNT(*) FILTER (WHERE f.status = 'FAILED')
        * 100.0 / COUNT(*), 2
    ) AS failure_rate_pct,
    'HIGH_FAILURE_RATE' AS risk_flag
FROM dwh.fact_transactions f
JOIN dwh.dim_account a
    ON f.account_key = a.account_key
GROUP BY a.account_id
HAVING COUNT(*) >= 10
    AND COUNT(*) FILTER (WHERE f.status = 'FAILED')
        * 100.0 / COUNT(*) >= 30
ORDER BY failure_rate_pct DESC;