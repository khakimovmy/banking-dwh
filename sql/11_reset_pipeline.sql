DROP VIEW IF EXISTS dq.staging_dwh_mismatches;
DROP VIEW IF EXISTS dq.source_staging_mismatches;
DROP VIEW IF EXISTS dq.reconciliation_report;

TRUNCATE TABLE
    dwh.fact_transactions,
    dwh.dim_customer,
    dwh.dim_account,
    dwh.dim_currency,
    dwh.dim_date
RESTART IDENTITY;

DROP TABLE IF EXISTS dq.transactions_quarantine;
DROP TABLE IF EXISTS staging.transactions;
DROP VIEW IF EXISTS staging.transactions_validated;
DROP TABLE IF EXISTS staging.transactions_deduplicated;
DROP TABLE IF EXISTS staging.accounts;
DROP TABLE IF EXISTS staging.customers;