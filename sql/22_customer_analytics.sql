SELECT
    c.customer_id,
    c.full_name,
    c.country,
    COUNT(*) AS completed_transactions,
    SUM(f.amount_uzs) AS turnover_uzs,
    DENSE_RANK() OVER (
        ORDER BY SUM(f.amount_uzs) DESC
    ) AS customer_rank
FROM dwh.fact_transactions f
JOIN dwh.dim_customer c
    ON f.customer_key = c.customer_key
WHERE f.status = 'COMPLETED'
GROUP BY c.customer_id, c.full_name, c.country
ORDER BY turnover_uzs DESC, c.customer_id
LIMIT 10;

WITH customer_turnover AS (
    SELECT
        c.customer_key,
        COALESCE(SUM(f.amount_uzs), 0) AS turnover_uzs
    FROM dwh.dim_customer c
    LEFT JOIN dwh.fact_transactions f
        ON c.customer_key = f.customer_key
        AND f.status = 'COMPLETED'
    GROUP BY c.customer_key
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN turnover_uzs >= 1000000000 THEN 'Premium'
            WHEN turnover_uzs >= 100000000 THEN 'Standard'
            WHEN turnover_uzs > 0 THEN 'Basic'
            ELSE 'Inactive'
        END AS segment
    FROM customer_turnover
)
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)
        AS customer_share_pct,
    SUM(turnover_uzs) AS total_turnover_uzs,
    ROUND(AVG(turnover_uzs), 2) AS avg_turnover_uzs
FROM segmented
GROUP BY segment
ORDER BY total_turnover_uzs DESC;

SELECT
    c.country,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(f.transaction_id) AS completed_transactions,
    COALESCE(SUM(f.amount_uzs), 0) AS turnover_uzs,
    ROUND(AVG(f.amount_uzs), 2) AS avg_transaction_uzs
FROM dwh.dim_customer c
LEFT JOIN dwh.fact_transactions f
    ON c.customer_key = f.customer_key
    AND f.status = 'COMPLETED'
GROUP BY c.country
ORDER BY turnover_uzs DESC;