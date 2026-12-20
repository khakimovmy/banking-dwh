CREATE TABLE staging.customers AS
SELECT
    customer_id,
    NULLIF(TRIM(full_name), '') AS full_name,
    birth_date,
    TRIM(country) AS country,
    created_at,
    NULLIF(TRIM(full_name), '') IS NOT NULL
        AS is_complete
FROM raw.customers;

CREATE TABLE staging.accounts AS
SELECT
    account_id,
    customer_id,
    UPPER(TRIM(currency)) AS currency,
    UPPER(TRIM(status)) AS status,
    opened_at
FROM raw.accounts;


SELECT is_complete, COUNT(*)
FROM staging.customers
GROUP BY is_complete;

SELECT COUNT(*)
FROM staging.accounts;
