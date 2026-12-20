'4.1. Fact и Dimension Tables
В DWH таблицы обычно разделяются на два типа.
Характеристика	Fact Table	Dimension Table
Назначение	Хранение событий и показателей	Описание событий
Данные	Суммы, количества	Имена, даты, категории
Размер	Обычно большой	Обычно небольшой
Пример	Транзакции	Клиенты, валюты

Star Schema (схема звезды) — модель данных, в которой центральная таблица фактов напрямую связана с таблицами измерений.

4.4. Natural Key и Surrogate Key
Характеристика	Natural Key	Surrogate Key
Происхождение	Исходная система	DWH
Пример	customer_id	customer_key
Назначение	Идентификация бизнес-объекта	Идентификация записи в DWH


4.5. Планируемые таблицы
Таблица	Тип
dwh.dim_customer	Dimension
dwh.dim_account	Dimension
dwh.dim_currency	Dimension
dwh.dim_date	Dimension
dwh.fact_transactions	Fact