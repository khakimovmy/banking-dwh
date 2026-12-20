SELECT *
FROM {{ source('dwh', 'fact_transactions') }}
WHERE amount_uzs IS NULL
   OR exchange_rate IS NULL
   OR exchange_rate <= 0
   OR amount_uzs <> ROUND(amount * exchange_rate, 2)