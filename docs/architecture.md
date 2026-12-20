# System Architecture

## Overview

The Banking Data Warehouse & Data Quality System
implements an end-to-end ELT pipeline for synthetic
banking data using PostgreSQL, Python, dbt and Excel.

## Architecture Diagram

```mermaid
flowchart TD
    A["Source Systems<br/>Python + Faker"] --> B["Source Layer"]
    B --> C["Raw Layer"]
    C --> D["Staging Layer"]

    C -.-> Q1["Raw Data Quality Checks"]

    D --> E["Data Cleansing and Deduplication"]
    E --> F["Valid Transactions"]
    E --> G["Quarantine<br/>180 rejected transactions"]

    F --> H["Data Warehouse"]

    subgraph DWH["Star Schema"]
        H --> I["fact_transactions"]
        J["dim_customer"] --> I
        K["dim_account"] --> I
        L["dim_currency"] --> I
        M["dim_date"] --> I
    end

    I --> N["DWH Data Quality Checks"]
    I --> O["Data Reconciliation"]

    N --> P{"Validation Gate"}
    O --> P

    P -->|PASS| R["COMMIT"]
    P -->|FAIL| S["ROLLBACK"]

    R --> T["Analytics and Reporting"]
    R --> U["Independent dbt Tests"]

    T --> V["Python Excel Export"]
    V --> W["Excel Dashboard"]

    classDef source fill:#17365D,color:#fff
    classDef warehouse fill:#2563EB,color:#fff
    classDef success fill:#DCFCE7,color:#166534
    classDef failure fill:#FEE2E2,color:#991B1B

    class A,B,C source
    class H,I,J,K,L,M warehouse
    class R,W success
    class G,S failure
```

## Technology Stack

| Technology | Responsibility |
|---|---|
| PostgreSQL | Data storage and transformation |
| SQL | Profiling, ELT, reconciliation and analytics |
| Python | Data generation, orchestration and reporting |
| Faker | Synthetic data generation |
| dbt | Independent data quality testing |
| pandas | Data extraction and tabular processing |
| openpyxl | Excel formatting and visualization |
| Excel | Business intelligence dashboard |

## Design Decisions

- Layered data warehouse architecture.
- Star schema with four dimensions.
- Full-refresh ELT strategy.
- Transactional execution with automatic rollback.
- Quarantine for invalid transactions.
- Independent dbt validation.
- Automated Excel reporting.

## Current Limitations

- Synthetic banking data.
- No incremental loading.
- No Slowly Changing Dimension Type 2.
- dbt tests run independently of the ELT pipeline.
- Reconciliation history is not persisted.
- No production scheduling infrastructure.
