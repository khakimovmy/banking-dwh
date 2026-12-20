CREATE OR REPLACE VIEW dq.staging_dwh_mismatches AS

WITH target AS (
    SELECT
        f.transaction_id,
        a.account_id,
        c.customer_id,
        cur.currency_code AS currency,
        f.amount,
        f.transaction_type,
        f.transaction_date,
        f.status,
        f.exchange_rate,
        f.amount_uzs,
        d.full_date
    FROM dwh.fact_transactions f
    JOIN dwh.dim_account a
        ON f.account_key = a.account_key
    JOIN dwh.dim_customer c
        ON f.customer_key = c.customer_key
    JOIN dwh.dim_currency cur
        ON f.currency_key = cur.currency_key
    JOIN dwh.dim_date d
        ON f.date_key = d.date_key
),
expected AS (
    SELECT
        t.*,
        a.customer_id,
        r.rate AS exchange_rate,
        ROUND(t.amount * r.rate, 2) AS amount_uzs
    FROM staging.transactions t
    JOIN staging.accounts a
        ON t.account_id = a.account_id
    JOIN raw.exchange_rates r
        ON t.currency = r.currency
        AND t.transaction_date::DATE = r.rate_date
        AND r.base_currency = 'UZS'
        AND r.rate > 0
)
SELECT
    COALESCE(s.transaction_id, t.transaction_id)
        AS transaction_id,
    CASE
        WHEN s.transaction_id IS NULL
            THEN 'Unexpected DWH record'
        WHEN t.transaction_id IS NULL
            THEN 'Missing DWH record'
        ELSE 'Attribute mismatch'
    END AS mismatch_reason
FROM expected s
FULL OUTER JOIN target t
    ON s.transaction_id = t.transaction_id
WHERE s.transaction_id IS NULL
   OR t.transaction_id IS NULL
   OR s.account_id IS DISTINCT FROM t.account_id
   OR s.customer_id IS DISTINCT FROM t.customer_id
   OR s.currency IS DISTINCT FROM t.currency
   OR s.amount IS DISTINCT FROM t.amount
   OR s.transaction_type IS DISTINCT FROM t.transaction_type
   OR s.transaction_date IS DISTINCT FROM t.transaction_date
   OR s.status IS DISTINCT FROM t.status
   OR s.exchange_rate IS DISTINCT FROM t.exchange_rate
   OR s.amount_uzs IS DISTINCT FROM t.amount_uzs
   OR s.transaction_date::DATE IS DISTINCT FROM t.full_date;

CREATE OR REPLACE VIEW dq.source_staging_mismatches AS
SELECT
    t.transaction_id
FROM staging.transactions t
LEFT JOIN source.transactions s
    ON t.transaction_id = s.transaction_id
WHERE s.transaction_id IS NULL
   OR t.account_id IS DISTINCT FROM s.account_id
   OR t.amount IS DISTINCT FROM s.amount
   OR t.currency IS DISTINCT FROM s.currency
   OR t.transaction_type IS DISTINCT FROM s.transaction_type
   OR t.transaction_date IS DISTINCT FROM s.transaction_date
   OR t.status IS DISTINCT FROM s.status;