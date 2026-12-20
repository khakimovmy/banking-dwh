SELECT *
FROM {{ source('dwh', 'dim_customer') }}
WHERE is_complete IS DISTINCT FROM
    (NULLIF(TRIM(full_name), '') IS NOT NULL)