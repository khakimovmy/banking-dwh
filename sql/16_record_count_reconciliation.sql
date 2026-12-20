WITH counts AS (
    SELECT
        (SELECT COUNT(*) FROM source.transactions)
            AS source_count,

        (SELECT COUNT(*) FROM raw.transactions)
            AS raw_count,

        (SELECT COUNT(*) FROM raw.transactions) -
        (SELECT COUNT(*)
         FROM staging.transactions_deduplicated)
            AS duplicate_count,

        (SELECT COUNT(*) FROM dq.transactions_quarantine)
            AS quarantine_count,

        (SELECT COUNT(*) FROM staging.transactions)
            AS staging_count,

        (SELECT COUNT(*) FROM dwh.fact_transactions)
            AS dwh_count
)
SELECT
    *,
    raw_count - duplicate_count - quarantine_count
        - staging_count AS raw_staging_difference,

    staging_count - dwh_count
        AS staging_dwh_difference,

    source_count - quarantine_count - dwh_count
        AS source_dwh_difference,

    CASE
        WHEN raw_count - duplicate_count - quarantine_count
             = staging_count
         AND staging_count = dwh_count
         AND source_count - quarantine_count = dwh_count
        THEN 'PASS'
        ELSE 'FAIL'
    END AS reconciliation_status
FROM counts;