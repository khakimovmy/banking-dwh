# Banking Data Warehouse & Data Quality System

An end-to-end banking data warehouse project focused on
data engineering, data quality, financial reconciliation
and business analytics using PostgreSQL, Python, dbt
and Excel.

## Project Overview

This project simulates a banking data environment where
data from multiple source systems is consolidated,
validated, transformed and loaded into a centralized
data warehouse for analytical and reporting purposes.

The project demonstrates practical skills relevant to
Data Analytics, Data Warehousing and RegTech.

## Key Results

| Metric | Result |
|---|---:|
| Source customers | 10,000 |
| Source accounts | 15,000 |
| Source transactions | 100,000 |
| Exchange rate records | 1,095 |
| Raw transactions | 100,200 |
| Duplicate records removed | 200 |
| Invalid transactions quarantined | 180 |
| Valid transactions loaded | 99,820 |
| Data quality rules | 5 |
| DQ violations before cleansing | 430 |
| DQ violations after cleansing | 50 |
| DQ violation reduction | 88.37% |
| dbt tests passed | 30/30 |
| Aggregate reconciliation checks | 7/7 |
| Row-level mismatches | 0 |
| Financial reconciliation difference | 0.00 |
| Observed ELT execution time | 4.57 seconds |

The remaining 50 data quality violations represent
incomplete customer names intentionally retained
and flagged according to business rules.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database and data warehouse |
| SQL | Transformation, validation and analytics |
| Python | Data generation and ELT orchestration |
| dbt | Independent data quality testing |
| Faker | Synthetic banking data generation |
| pandas | Data extraction and Excel export |
| openpyxl | Automated Excel dashboard |
| Excel | Business intelligence and reporting |
| Git | Version control |

## System Architecture

```mermaid
flowchart LR
    A[Source Systems] --> B[Raw Layer]
    B --> C[Staging Layer]
    C --> D[Data Warehouse]
    C --> E[Quarantine]
    D --> F[Validation Gate]
    F --> G[Analytics]
    G --> H[Excel Dashboard]
    D -.-> I[dbt Tests]
    B -.-> J[Data Quality Checks]
    D -.-> J
    D -.-> K[Reconciliation]
    J --> F
    K --> F
```

Detailed architecture:
[System Architecture](docs/architecture.md)

## Data Warehouse Model

The warehouse follows a dimensional Star Schema.

### Fact Table

- fact_transactions

### Dimension Tables

- dim_customer
- dim_account
- dim_currency
- dim_date

Grain: one unique, validated banking transaction.

The warehouse uses surrogate dimension keys and
converts transaction amounts into UZS using
daily exchange rates.

[Data Model Documentation](docs/data_model.md)

## Data Quality Framework

| Rule | Description | Detected | Action |
|---|---|---:|---|
| DQ001 | Missing customer name | 50 | Retain and flag |
| DQ002 | Invalid transaction amount | 100 | Quarantine |
| DQ003 | Invalid currency | 50 | Quarantine |
| DQ004 | Orphan account reference | 30 | Quarantine |
| DQ005 | Duplicate transaction | 200 | Deduplicate |

The framework includes:

- Data profiling and root cause investigation.
- Automated raw and DWH quality checks.
- Data quality metrics and execution history.
- Quarantine of invalid transactions.
- Critical validation gates.
- Transactional rollback on validation failure.

### Documentation

- [Data Quality Rules](docs/data_quality_rules.md)
- [Data Quality Report](docs/data_quality_report.md)
- [Source-to-Target Mapping](docs/source_to_target_mapping.xlsx)

## ELT Pipeline

The automated full-refresh pipeline performs:

1. Raw data quality validation.
2. Reset of transformation layers.
3. Data cleansing and standardization.
4. Transaction deduplication.
5. Quarantine of invalid records.
6. Dimension loading.
7. Fact table loading.
8. DWH data quality validation.
9. Aggregate and row-level reconciliation.
10. Commit or rollback.

All transformation and validation steps execute
within a single database transaction.

## Data Reconciliation

The reconciliation framework validates:

- Source, raw, staging and DWH record counts.
- Transaction amounts by currency.
- Converted transaction amounts in UZS.
- Source-to-staging attribute consistency.
- Staging-to-DWH attribute consistency.

Results:

- Aggregate reconciliation: 7/7 PASS.
- Row-level mismatches: 0.
- Financial differences: 0.00.

## dbt Testing

The project includes 30 independent dbt tests:

- Primary key uniqueness.
- Not-null constraints.
- Referential integrity.
- Accepted values.
- Positive transaction amounts.
- Currency conversion accuracy.
- Customer completeness consistency.
- Transaction date consistency.

Test result: PASS=30, WARN=0, ERROR=0.

## Business Analytics

### Banking KPIs

| KPI | Result |
|---|---:|
| Total transactions | 99,820 |
| Completed transactions | 93,706 |
| Failed transactions | 4,128 |
| Pending transactions | 1,986 |
| Transacting customers | 7,740 |
| Transacting accounts | 14,987 |
| Transaction success rate | 93.87% |
| Total turnover (UZS) | 2,545,071,793,095.60 |
| Average completed transaction (UZS) | 27,160,179.64 |

Turnover represents the gross value of completed
transactions, not bank revenue or profit.

### Analytical Capabilities

- Monthly transaction trends.
- Month-over-month turnover growth.
- Transaction type analysis.
- Customer ranking and segmentation.
- Geographic analysis.
- Transaction risk indicators.

### Risk and Anomaly Analysis

| Risk Indicator | Detected |
|---|---:|
| High-value transactions | 938 |
| High-frequency account-days | 0 |
| High-failure-rate accounts | 3 |

These indicators are illustrative statistical rules,
not confirmed fraud cases or regulatory AML controls.

## Excel Dashboard

The automated reporting solution includes:

- 12 worksheets.
- 4 dynamic KPI cards.
- 5 analytical charts.
- Customer segmentation.
- Transaction and geographic analysis.
- Data quality and reconciliation reports.
- Risk analysis.

[Download Excel Dashboard](reports/banking_dashboard.xlsx)

## Project Structure

    banking-dwh/
    ├── banking_dbt/
    ├── data/
    ├── docs/
    ├── reports/
    ├── scripts/
    ├── sql/
    ├── tests/
    ├── .env.example
    ├── .gitignore
    ├── requirements.txt
    └── README.md

## Installation

Clone the repository and install Python dependencies:

    pip install -r requirements.txt

Create a local .env file using .env.example
and configure PostgreSQL credentials.

The database must be initialized and populated
before running the ELT pipeline.

For detailed installation and reproduction instructions,
see the [Setup Guide](docs/setup_guide.md).

## Pipeline Execution

Run the ELT pipeline:

    python scripts/run_elt_pipeline.py

Run independent dbt tests:

    cd banking_dbt
    dbt test
    cd ..

Generate the Excel report:

    python scripts/export_excel_report.py
    python scripts/format_excel_dashboard.py

## Current Limitations

- Synthetic data and simulated exchange rates.
- Full-refresh loading rather than incremental ELT.
- No Slowly Changing Dimension Type 2.
- No production scheduling infrastructure.
- dbt tests are executed independently.
- Failed pipeline runs do not retain transactional DQ logs.
- Reconciliation history is not persisted.
- Customer segmentation uses illustrative thresholds.
- The first and last reporting months are incomplete.

## Future Improvements

- Incremental ELT and CDC.
- Apache Airflow orchestration.
- Slowly Changing Dimensions.
- Persistent reconciliation and pipeline audit logs.
- Integration of dbt tests into automated workflows.
- Power BI dashboard.
- CI/CD using GitHub Actions.

## Author

Mukhammadyusuf

Aspiring Data Analyst

Interests: SQL, Data Warehousing, Data Quality,
RegTech and Business Intelligence.

## Disclaimer

This is an educational portfolio project.
All banking records are synthetically generated.
No real customer or confidential banking data is used.