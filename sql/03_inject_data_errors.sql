-- Ошибка №1 - пропущенные имена (50 записей).
UPDATE raw.customers
SET full_name = NULL
WHERE customer_id BETWEEN 1 AND 50;

-- Ошибка №2 - отрицательные суммы (100 записей).
UPDATE raw.transactions
SET amount = -ABS(amount)
WHERE transaction_id BETWEEN 1 AND 100;

-- Ошибка №3 - некорректная валюта (50 записей).
UPDATE raw.transactions
SET currency = 'XXX'
WHERE transaction_id BETWEEN 101 AND 150;

-- Ошибка №4 - несуществующие счета (30 записей).
UPDATE raw.transactions
SET account_id = 999999
WHERE transaction_id BETWEEN 151 AND 180;

-- Ошибка №5 - дубликаты транзакций (200 дополнительных записей).
INSERT INTO raw.transactions
SELECT *
FROM raw.transactions
WHERE transaction_id BETWEEN 181 AND 300

-- Проверка
SELECT COUNT(*) FROM raw.transactions
