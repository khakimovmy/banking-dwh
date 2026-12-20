import random
from datetime import date, timedelta
from psycopg2.extras import execute_values
from db_connection import get_connection

random.seed(42)

END_DATE = date(2026, 12, 18)
START_DATE = END_DATE - timedelta(days=364)

rates = []
rate_id = 1

for day in range(365):
    rate_date = START_DATE + timedelta(days=day)

    currencies = {
        "UZS": 1.0,
        "USD": round(random.uniform(12000, 13000), 8),
        "EUR": round(random.uniform(13500, 14500), 8)
    }

    for currency, rate in currencies.items():
        rates.append((
            rate_id,
            currency,
            "UZS",
            rate,
            rate_date
        ))

        rate_id += 1

conn = get_connection()

with conn:
    with conn.cursor() as cursor:
        execute_values(cursor, """
            INSERT INTO source.exchange_rates (
                rate_id,
                currency,
                base_currency,
                rate,
                rate_date
            ) VALUES %s
        """, rates)

conn.close()

print(f"{len(rates)} exchange rates inserted successfully!")