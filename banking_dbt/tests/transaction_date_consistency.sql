SELECT f.transaction_id
FROM {{ source('dwh', 'fact_transactions') }} f
JOIN {{ source('dwh', 'dim_date') }} d
    ON f.date_key = d.date_key
WHERE f.transaction_date::DATE
    IS DISTINCT FROM d.full_date