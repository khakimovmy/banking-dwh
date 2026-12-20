WITH checks AS (

    -- DQ001: Customer completeness
    SELECT
        'DQ001' AS rule_code,
        'dwh.dim_customer' AS table_name,
        'Missing customer name' AS check_name,
        COUNT(*) AS total_records,
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM(full_name), '') IS NULL
        ) AS failed_records
    FROM dwh.dim_customer

    UNION ALL

    -- DQ002: Amount validity
    SELECT
        'DQ002',
        'dwh.fact_transactions',
        'Invalid transaction amount',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE amount IS NULL OR amount <= 0
        )
    FROM dwh.fact_transactions

    UNION ALL

    -- DQ003: Currency validity
    SELECT
        'DQ003',
        'dwh.fact_transactions',
        'Invalid transaction currency',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE c.currency_code IS NULL
               OR c.currency_code NOT IN ('UZS', 'USD', 'EUR')
        )
    FROM dwh.fact_transactions f
    LEFT JOIN dwh.dim_currency c
        ON f.currency_key = c.currency_key

    UNION ALL

    -- DQ004: Referential integrity
    SELECT
        'DQ004',
        'dwh.fact_transactions',
        'Account not found',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE a.account_key IS NULL
        )
    FROM dwh.fact_transactions f
    LEFT JOIN dwh.dim_account a
        ON f.account_key = a.account_key

    UNION ALL

    -- DQ005: Transaction uniqueness
    SELECT
        'DQ005',
        'dwh.fact_transactions',
        'Duplicate transaction ID',
        COUNT(*),
        COUNT(*) - COUNT(DISTINCT transaction_id)
    FROM dwh.fact_transactions
),
run AS (
    SELECT %s::UUID AS run_id
)

INSERT INTO dq.check_results (
    run_id,
    rule_code,
    table_name,
    check_name,
    total_records,
    failed_records,
    status
)
SELECT
    run.run_id,
    checks.rule_code,
    checks.table_name,
    checks.check_name,
    checks.total_records,
    checks.failed_records,
    CASE
        WHEN failed_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM checks
CROSS JOIN run;

SELECT
    rule_code,
    table_name,
    total_records,
    failed_records,
    quality_score,
    status
FROM dq.quality_metrics
WHERE run_id = (
    SELECT run_id
    FROM dq.check_results
    ORDER BY check_id DESC
    LIMIT 1
)
ORDER BY rule_code;