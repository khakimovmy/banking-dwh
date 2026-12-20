SELECT *
FROM {{ source('dwh', 'fact_transactions') }}
WHERE amount <= 0
   OR amount IS NULL