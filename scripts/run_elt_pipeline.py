from pathlib import Path
from datetime import datetime
from uuid import uuid4
from db_connection import get_connection

SQL_DIR = Path(__file__).resolve().parent.parent / "sql"

SCRIPTS = [
    "13_run_dq_checks.sql",
    "11_reset_pipeline.sql",
    "07_staging_layer.sql",
    "08_transaction_cleansing.sql",
    "09_load_dimensions.sql",
    "10_load_fact_transactions.sql",
    "15_dwh_quality_checks.sql",
    "18_source_to_target_reconciliation.sql",
    "19_reconciliation_report.sql"
]

DQ_SCRIPTS = {
    "13_run_dq_checks.sql",
    "15_dwh_quality_checks.sql"
}

run_id = str(uuid4())
start_time = datetime.now()
conn = get_connection()

print(f"Run ID: {run_id}")

try:
    with conn:
        with conn.cursor() as cursor:

            # Aggregate reconciliation
            cursor.execute("""
                SELECT check_code, check_name, difference
                FROM dq.reconciliation_report
                WHERE status = 'FAIL'
            """)

            reconciliation_errors = cursor.fetchall()

            if reconciliation_errors:
                raise ValueError(
                    f"Reconciliation failed: {reconciliation_errors}"
                )

            # Row-level reconciliation
            cursor.execute("""
                SELECT
                    (SELECT COUNT(*)
                     FROM dq.staging_dwh_mismatches),
                    (SELECT COUNT(*)
                     FROM dq.source_staging_mismatches)
            """)

            staging_errors, source_errors = cursor.fetchone()

            if staging_errors or source_errors:
                raise ValueError(
                    f"Row-level mismatches: "
                    f"Staging-DWH={staging_errors}, "
                    f"Source-Staging={source_errors}"
                )

            for script in SCRIPTS:
                print(f"Running: {script}")

                sql = (SQL_DIR / script).read_text(
                    encoding="utf-8"
                )

                if script in DQ_SCRIPTS:
                    cursor.execute(sql, (run_id,))
                else:
                    cursor.execute(sql)

            # Check critical DWH violations
            cursor.execute("""
                SELECT rule_code, failed_records
                FROM dq.check_results
                WHERE run_id = %s
                  AND table_name LIKE 'dwh.%%'
                  AND rule_code <> 'DQ001'
                  AND status = 'FAIL'
            """, (run_id,))

            critical_errors = cursor.fetchall()

            if critical_errors:
                raise ValueError(
                    f"Critical DQ errors: {critical_errors}"
                )

            # Check fact count
            cursor.execute("""
                SELECT COUNT(*)
                FROM dwh.fact_transactions
            """)

            fact_count = cursor.fetchone()[0]

            if fact_count != 99820:
                raise ValueError(
                    f"Unexpected fact count: {fact_count}"
                )

    print("ELT pipeline completed successfully!")
    print("Critical DQ checks: PASSED")
    print(f"Transactions loaded: {fact_count}")

except Exception as error:
    print(f"Pipeline failed: {error}")
    raise

finally:
    conn.close()

print(f"Execution time: {datetime.now() - start_time}")
print("Reconciliation checks: PASSED")
print("Row-level mismatches: 0")