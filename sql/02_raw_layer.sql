-- Создание Raw-таблиц
CREATE TABLE raw.customers AS
SELECT * FROM source.customers;

CREATE TABLE raw.accounts AS
SELECT * FROM source.accounts;

CREATE TABLE raw.transactions AS
SELECT * FROM source.transactions;

CREATE TABLE raw.exchange_rates AS
SELECT * FROM source.exchange_rates;


-- Добавление метаданных
ALTER TABLE raw.customers
ADD COLUMN loaded_at TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN source_system VARCHAR(50) DEFAULT 'CRM';

ALTER TABLE raw.accounts
ADD COLUMN loaded_at TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN source_system VARCHAR(50) DEFAULT 'CORE_BANKING';

ALTER TABLE raw.transactions
ADD COLUMN loaded_at  TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN source_system VARCHAR(50) DEFAULT 'TRANSACTION_SYSTEM';

ALTER TABLE raw.exchange_rates
ADD COLUMN loaded_at TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN source_system VARCHAR(50) DEFAULT 'FX_SYSTEM';
