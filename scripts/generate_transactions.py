import random
from datetime import datetime, timedelta
from psycopg2.extras import execute_values
from db_connection import get_connection

random.seed(42)

NUM_TRANSACTIONS = 100000
END_DATE = datetime(2026, 12, 18)
START_DATE = END_DATE - timedelta(days=364)

conn = get_connection()

with conn:
    with conn.cursor() as cursor:
        cursor.execute("""
            SELECT account_id, currency, opened_at
            FROM source.accounts
            ORDER BY account_id
        """)

        accounts = cursor.fetchall()
        transactions = []

        for transaction_id in range(1, NUM_TRANSACTIONS + 1):
            account_id, currency, opened_at = random.choice(accounts)

            start_date = max(opened_at, START_DATE)

            transaction_date = start_date + timedelta(
                seconds=random.randint(
                    0,
                    int((END_DATE - start_date).total_seconds())
                )
            )

            if currency == "UZS":
                amount = round(random.uniform(10000, 50000000), 2)
            else:
                amount = round(random.uniform(10, 5000), 2)

            transactions.append((
                transaction_id,
                account_id,
                amount,
                currency,
                random.choices(
                    ["DEPOSIT", "WITHDRAWAL", "TRANSFER", "PAYMENT"],
                    weights=[25, 20, 30, 25]
                )[0],
                transaction_date,
                random.choices(
                    ["COMPLETED", "FAILED", "PENDING"],
                    weights=[94, 4, 2]
                )[0]
            ))

        execute_values(cursor, """
            INSERT INTO source.transactions (
                transaction_id,
                account_id,
                amount,
                currency,
                transaction_type,
                transaction_date,
                status
            ) VALUES %s
        """, transactions, page_size=5000)

conn.close()

print(f"{len(transactions)} transactions inserted successfully!")