# Installation and Reproduction Guide

## 1. Prerequisites

- Python 3.10 or higher (subject to dependency compatibility)
- PostgreSQL
- pgAdmin or another PostgreSQL client
- Git
- Microsoft Excel

## 2. Clone the Repository

After the repository is published, clone it using
its GitHub URL and navigate to the project directory.

## 3. Create a Virtual Environment

    python -m venv .venv

Windows:

    .venv\Scripts\activate

Linux / macOS:

    source .venv/bin/activate

## 4. Install Dependencies

    pip install -r requirements.txt

## 5. Configure Environment Variables

Create a local .env file based on .env.example.

    DB_HOST=localhost
    DB_PORT=5432
    DB_NAME=banking_dwh
    DB_USER=postgres
    DB_PASSWORD=your_password_here

Never commit the .env file to version control.

## 6. Initialize PostgreSQL

Open pgAdmin and execute:

    sql/00_init_database.sql

First create the banking_dwh database while connected
to the default postgres database.

Reconnect to banking_dwh before executing the
remaining schema and table creation statements.

## 7. Generate Source Data

Run the following scripts in order:

    python scripts/generate_customers.py
    python scripts/generate_accounts.py
    python scripts/generate_transactions.py
    python scripts/generate_exchange_rates.py

Expected source records:

| Table | Records |
|---|---:|
| source.customers | 10,000 |
| source.accounts | 15,000 |
| source.transactions | 100,000 |
| source.exchange_rates | 1,095 |

## 8. Initialize Raw and DWH Layers

Execute the following SQL files in pgAdmin:

| Script | Purpose |
|---|---|
| 01_data_profiling.sql | Source data profiling |
| 02_raw_layer.sql | Raw layer initialization |
| 03_inject_data_errors.sql | Controlled DQ error injection |
| 04_data_quality_analysis.sql | Raw data quality analysis |
| 06_create_dwh_tables.sql | Star schema creation |
| 12_create_dq_results.sql | DQ execution history |
| 14_data_quality_metrics.sql | DQ monitoring view |

The 05_root_cause_analysis.sql script documents
the investigation of incomplete duplicate injection.

Use its corrective statements only if the expected
200 duplicate records have not been created.

Expected raw transaction count: 100,200.

## 9. Run the ELT Pipeline

    python scripts/run_elt_pipeline.py

Expected output:

    ELT pipeline completed successfully!
    Critical DQ checks: PASSED
    Transactions loaded: 99820
    Reconciliation checks: PASSED
    Row-level mismatches: 0

The pipeline supports repeated full-refresh execution.

## 10. Configure dbt

Create a local profiles.yml file in the ~/.dbt/
directory.

    banking_dbt:
      target: dev
      outputs:
        dev:
          type: postgres
          host: localhost
          user: postgres
          password: "{{ env_var('DB_PASSWORD') }}"
          port: 5432
          dbname: banking_dwh
          schema: dbt_dev
          threads: 4

Set DB_PASSWORD as an environment variable in
the terminal before running dbt.

The Python .env file is not automatically loaded
by the dbt CLI.

Verify the connection and run the tests:

    cd banking_dbt
    dbt debug
    dbt test
    cd ..

Expected test result:

    PASS=30
    WARN=0
    ERROR=0

## 11. Generate Excel Dashboard

    python scripts/export_excel_report.py
    python scripts/format_excel_dashboard.py

Output:

    reports/banking_dashboard.xlsx

Open the workbook in Microsoft Excel to recalculate
the dashboard formulas and display the charts.

## 12. Verify Results

| Metric | Expected |
|---|---:|
| Raw transactions | 100,200 |
| Duplicate records | 200 |
| Quarantined transactions | 180 |
| Valid DWH transactions | 99,820 |
| dbt tests passed | 30/30 |
| Reconciliation checks passed | 7/7 |
| Row-level mismatches | 0 |
| Excel worksheets | 12 |

## 13. Reproduction Notes

- Initial setup is intended for an empty database.
- Do not repeat source generation or error injection
  without resetting the corresponding tables.
- The ELT pipeline can be executed repeatedly.
- Synthetic data generation uses fixed random seeds.
- Exact generated values may depend on library versions.
- Execution time depends on hardware and database settings.
- All data is synthetic.
