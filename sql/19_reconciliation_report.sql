CREATE OR REPLACE VIEW dq.reconciliation_report AS

WITH checks AS (

    -- REC001: Raw to Staging count
    SELECT
        'REC001' AS check_code,
        'Raw to Staging count' AS check_name,
        (SELECT COUNT(*) FROM staging.transactions_deduplicated)
        - (SELECT COUNT(*) FROM dq.transactions_quarantine)
            AS expected_value,
        (SELECT COUNT(*) FROM staging.transactions)
            AS actual_value

    UNION ALL

    -- REC002: Staging to DWH count
    SELECT
        'REC002',
        'Staging to DWH count',
        (SELECT COUNT(*) FROM staging.transactions),
        (SELECT COUNT(*) FROM dwh.fact_transactions)

    UNION ALL

    -- REC003: Source to DWH count
    SELECT
        'REC003',
        'Source to DWH count',
        (SELECT COUNT(*) FROM source.transactions)
        - (SELECT COUNT(*) FROM dq.transactions_quarantine),
        (SELECT COUNT(*) FROM dwh.fact_transactions)

    UNION ALL

    -- REC004: EUR amount
    SELECT
        'REC004',
        'EUR amount reconciliation',
        (SELECT SUM(amount)
         FROM staging.transactions
         WHERE currency = 'EUR'),
        (SELECT SUM(f.amount)
         FROM dwh.fact_transactions f
         JOIN dwh.dim_currency c
             ON f.currency_key = c.currency_key
         WHERE c.currency_code = 'EUR')

    UNION ALL

    -- REC005: USD amount
    SELECT
        'REC005',
        'USD amount reconciliation',
        (SELECT SUM(amount)
         FROM staging.transactions
         WHERE currency = 'USD'),
        (SELECT SUM(f.amount)
         FROM dwh.fact_transactions f
         JOIN dwh.dim_currency c
             ON f.currency_key = c.currency_key
         WHERE c.currency_code = 'USD')

    UNION ALL

    -- REC006: UZS amount
    SELECT
        'REC006',
        'UZS amount reconciliation',
        (SELECT SUM(amount)
         FROM staging.transactions
         WHERE currency = 'UZS'),
        (SELECT SUM(f.amount)
         FROM dwh.fact_transactions f
         JOIN dwh.dim_currency c
             ON f.currency_key = c.currency_key
         WHERE c.currency_code = 'UZS')

    UNION ALL

    -- REC007: Converted amount
    SELECT
        'REC007',
        'Currency conversion reconciliation',
        (SELECT SUM(ROUND(t.amount * r.rate, 2))
         FROM staging.transactions t
         JOIN raw.exchange_rates r
             ON t.currency = r.currency
             AND t.transaction_date::DATE = r.rate_date
             AND r.base_currency = 'UZS'
             AND r.rate > 0),
        (SELECT SUM(amount_uzs)
         FROM dwh.fact_transactions)
)
SELECT
    check_code,
    check_name,
    expected_value,
    actual_value,
    expected_value - actual_value AS difference,
    CASE
        WHEN expected_value = actual_value THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM checks;

SELECT *
FROM dq.reconciliation_report
ORDER BY check_code;

SELECT *
FROM dq.reconciliation_report
WHERE status = 'FAIL';