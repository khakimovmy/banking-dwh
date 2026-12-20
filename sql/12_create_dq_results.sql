CREATE TABLE IF NOT EXISTS dq.check_results (
    check_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_id UUID NOT NULL,
    rule_code VARCHAR(20) NOT NULL,
    table_name VARCHAR(100) NOT NULL,
    check_name VARCHAR(150) NOT NULL,
    total_records BIGINT NOT NULL,
    failed_records BIGINT NOT NULL,
    status VARCHAR(10) NOT NULL
        CHECK (status IN ('PASS', 'FAIL')),
    checked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (total_records >= 0),
    CHECK (failed_records BETWEEN 0 AND total_records)
);

SELECT * FROM dq.check_results;