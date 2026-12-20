import random
from faker import Faker
from psycopg2.extras import execute_values
from db_connection import get_connection

fake = Faker()
Faker.seed(42)
random.seed(42)

NUM_CUSTOMERS = 10000

customers = []

for customer_id in range(1, NUM_CUSTOMERS + 1):
    customers.append((
        customer_id,
        fake.name(),
        fake.date_of_birth(
            minimum_age=18,
            maximum_age=80
        ),
        random.choice([
            "Uzbekistan",
            "Kazakhstan",
            "Russia",
            "Turkey"
        ]),
        fake.date_time_between(
            start_date="-5y",
            end_date="-1y"
        )
    ))

query = """
    INSERT INTO source.customers (
        customer_id,
        full_name,
        birth_date,
        country,
        created_at
    ) VALUES %s
"""

with get_connection() as conn:
    with conn.cursor() as cursor:
        execute_values(cursor, query, customers)

conn.close()

print(f"{len(customers)} customers inserted successfully!")