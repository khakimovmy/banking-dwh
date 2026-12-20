from pathlib import Path

import pandas as pd
from db_connection import get_connection

BASE_DIR = Path(__file__).resolve().parent.parent
SQL_DIR = BASE_DIR / "sql"
REPORT_DIR = BASE_DIR / "reports"

REPORT_DIR.mkdir(exist_ok=True)

OUTPUT_FILE = REPORT_DIR / "banking_dashboard.xlsx"

REPORTS = {
    "KPIs": ("20_banking_kpis.sql", 0),
    "Monthly": ("21_transaction_analytics.sql", 0),
    "Transaction Types": ("21_transaction_analytics.sql", 1),
    "Top Customers": ("22_customer_analytics.sql", 0),
    "Customers": ("22_customer_analytics.sql", 1),
    "Geography": ("22_customer_analytics.sql", 2),
    "High Value": ("23_risk_anomaly_analysis.sql", 0),
    "High Frequency": ("23_risk_anomaly_analysis.sql", 1),
    "High Failure Rate": ("23_risk_anomaly_analysis.sql", 2)
}


def export_query(cursor, writer, sheet_name, query):
    cursor.execute(query)

    columns = [column[0] for column in cursor.description]
    rows = cursor.fetchall()

    df = pd.DataFrame(rows, columns=columns)
    df = df.map(
        lambda value: float(value)
        if isinstance(value, Decimal) else value
    )

    for col in df.select_dtypes(include=["datetimetz"]).columns:
        df[col] = df[col].dt.tz_convert("UTC").dt.tz_localize(None)

    df.to_excel(writer, sheet_name=sheet_name, index=False)

    print(f"Exported: {sheet_name} ({len(df)} rows)")


from decimal import Decimal

conn = get_connection()

try:
    with conn.cursor() as cursor:
        with pd.ExcelWriter(
            OUTPUT_FILE, engine="openpyxl"
        ) as writer:

            for sheet, (filename, index) in REPORTS.items():
                sql = (SQL_DIR / filename).read_text(
                    encoding="utf-8"
                )

                queries = [
                    q.strip()
                    for q in sql.split(";")
                    if q.strip()
                ]

                export_query(
                    cursor, writer, sheet, queries[index]
                )

            export_query(cursor, writer, "Data Quality", """
                SELECT *
                FROM dq.quality_metrics
                WHERE run_id = (
                    SELECT run_id
                    FROM dq.check_results
                    ORDER BY checked_at DESC, check_id DESC
                    LIMIT 1
                )
                ORDER BY table_name, rule_code
            """)

            export_query(cursor, writer, "Reconciliation", """
                SELECT *
                FROM dq.reconciliation_report
                ORDER BY check_code
            """)

    print(f"\nReport created: {OUTPUT_FILE}")

finally:
    conn.close()