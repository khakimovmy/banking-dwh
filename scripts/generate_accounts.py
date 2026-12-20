import random
from datetime import timedelta
from psycopg2.extras import execute_values
from db_connection import get_connection

random.seed(42)

NUM_ACCOUNTS = 15000

conn = get_connection()

with conn:
    with conn.cursor() as cursor:
        cursor.execute("""
            SELECT customer_id, created_at
            FROM source.customers
            ORDER BY customer_id
        """)

        customers = cursor.fetchall()
        accounts = []

        for account_id in range(1, NUM_ACCOUNTS + 1):
            customer_id, created_at = random.choice(customers)

            accounts.append((
                account_id,
                customer_id,
                random.choices(
                    ["UZS", "USD", "EUR"],
                    weights=[70, 20, 10]
                )[0],
                random.choices(
                    ["ACTIVE", "CLOSED", "BLOCKED"],
                    weights=[90, 7, 3]
                )[0],
                created_at + timedelta(
                    days=random.randint(0, 180)
                )
            ))

        execute_values(cursor, """
            INSERT INTO source.accounts (
                account_id,
                customer_id,
                currency,
                status,
                opened_at
            ) VALUES %s
        """, accounts)

conn.close()

print(f"{len(accounts)} accounts inserted successfully!")