WITH monthly AS (
    SELECT
        DATE_TRUNC('month', d.full_date)::DATE AS month,
        COUNT(*) AS total_transactions,
        COUNT(*) FILTER (
            WHERE f.status = 'COMPLETED'
        ) AS completed_transactions,
        ROUND(
            COUNT(*) FILTER (WHERE f.status = 'COMPLETED')
            * 100.0 / COUNT(*), 2
        ) AS success_rate,
        SUM(f.amount_uzs) FILTER (
            WHERE f.status = 'COMPLETED'
        ) AS turnover_uzs
    FROM dwh.fact_transactions f
    JOIN dwh.dim_date d
        ON f.date_key = d.date_key
    GROUP BY 1
)
SELECT
    *,
    LAG(turnover_uzs) OVER (
        ORDER BY month
    ) AS previous_month_turnover,
    ROUND(
        (turnover_uzs - LAG(turnover_uzs) OVER (ORDER BY month))
        * 100.0 /
        NULLIF(LAG(turnover_uzs) OVER (ORDER BY month), 0),
        2
    ) AS mom_growth_pct
FROM monthly
ORDER BY month;

SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE status = 'COMPLETED'
    ) AS completed_transactions,
    SUM(amount_uzs) FILTER (
        WHERE status = 'COMPLETED'
    ) AS turnover_uzs,
    ROUND(
        AVG(amount_uzs) FILTER (
            WHERE status = 'COMPLETED'
        ), 2
    ) AS avg_amount_uzs
FROM dwh.fact_transactions
GROUP BY transaction_type
ORDER BY turnover_uzs DESC;