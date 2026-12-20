WITH staging_totals AS (
    SELECT
        currency,
        COUNT(*) AS record_count,
        SUM(amount) AS total_amount
    FROM staging.transactions
    GROUP BY currency
),
dwh_totals AS (
    SELECT
        c.currency_code AS currency,
        COUNT(*) AS record_count,
        SUM(f.amount) AS total_amount
    FROM dwh.fact_transactions f
    JOIN dwh.dim_currency c
        ON f.currency_key = c.currency_key
    GROUP BY c.currency_code
)
SELECT
    COALESCE(s.currency, d.currency) AS currency,
    s.record_count AS staging_count,
    d.record_count AS dwh_count,
    s.total_amount AS staging_amount,
    d.total_amount AS dwh_amount,
    s.total_amount - d.total_amount AS difference,
    CASE
        WHEN s.total_amount = d.total_amount
         AND s.record_count = d.record_count
        THEN 'PASS'
        ELSE 'FAIL'
    END AS reconciliation_status
FROM staging_totals s
FULL OUTER JOIN dwh_totals d
    ON s.currency = d.currency
ORDER BY currency;

WITH expected AS (
    SELECT
        SUM(ROUND(t.amount * r.rate, 2)) AS total_uzs
    FROM staging.transactions t
    JOIN raw.exchange_rates r
        ON t.currency = r.currency
        AND t.transaction_date::DATE = r.rate_date
        AND r.base_currency = 'UZS'
),
actual AS (
    SELECT SUM(amount_uzs) AS total_uzs
    FROM dwh.fact_transactions
)
SELECT
    e.total_uzs AS expected_amount_uzs,
    a.total_uzs AS actual_amount_uzs,
    e.total_uzs - a.total_uzs AS difference,
    CASE
        WHEN e.total_uzs = a.total_uzs THEN 'PASS'
        ELSE 'FAIL'
    END AS reconciliation_status
FROM expected e
CROSS JOIN actual a;