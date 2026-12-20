WITH checks AS (

    -- DQ001: Missing customer name
    SELECT
        'DQ001' AS rule_code,
        'raw.customers' AS table_name,
        'Missing customer name' AS check_name,
        COUNT(*) AS total_records,
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM(full_name), '') IS NULL
        ) AS failed_records
    FROM raw.customers

    UNION ALL

    -- DQ002: Invalid transaction amount
    SELECT
        'DQ002',
        'raw.transactions',
        'Invalid transaction amount',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE amount IS NULL OR amount <= 0
        )
    FROM raw.transactions

    UNION ALL

    -- DQ003: Invalid currency
    SELECT
        'DQ003',
        'raw.transactions',
        'Invalid transaction currency',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE currency IS NULL
               OR currency NOT IN ('UZS', 'USD', 'EUR')
        )
    FROM raw.transactions

    UNION ALL

    -- DQ004: Orphan transactions
    SELECT
        'DQ004',
        'raw.transactions',
        'Account not found',
        COUNT(*),
        COUNT(*) FILTER (
            WHERE a.account_id IS NULL
        )
    FROM raw.transactions t
    LEFT JOIN raw.accounts a
        ON t.account_id = a.account_id

    UNION ALL

    -- DQ005: Duplicate transactions
    SELECT
        'DQ005',
        'raw.transactions',
        'Duplicate transaction ID',
        COUNT(*),
        COUNT(*) - COUNT(DISTINCT transaction_id)
    FROM raw.transactions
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
    check_name,
    total_records,
    failed_records,
    status
FROM dq.check_results
ORDER BY check_id;