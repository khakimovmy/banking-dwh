SELECT
    COUNT(*) AS total_transactions,

    COUNT(DISTINCT customer_key)
        AS transacting_customers,

    COUNT(DISTINCT account_key)
        AS transacting_accounts,

    COUNT(*) FILTER (
        WHERE status = 'COMPLETED'
    ) AS completed_transactions,

    COUNT(*) FILTER (
        WHERE status = 'FAILED'
    ) AS failed_transactions,

    COUNT(*) FILTER (
        WHERE status = 'PENDING'
    ) AS pending_transactions,

    ROUND(
        COUNT(*) FILTER (WHERE status = 'COMPLETED')
        * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS success_rate,

    SUM(amount_uzs) FILTER (
        WHERE status = 'COMPLETED'
    ) AS total_turnover_uzs,

    ROUND(
        AVG(amount_uzs) FILTER (
            WHERE status = 'COMPLETED'
        ), 2
    ) AS avg_transaction_uzs

FROM dwh.fact_transactions;