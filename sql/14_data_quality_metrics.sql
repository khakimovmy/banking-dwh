CREATE OR REPLACE VIEW dq.quality_metrics AS
SELECT
    run_id,
    rule_code,
    table_name,
    check_name,
    total_records,
    failed_records,
    total_records - failed_records AS passed_records,
    ROUND(
        failed_records * 100.0 /
        NULLIF(total_records, 0), 2
    ) AS error_rate,
    ROUND(
        (total_records - failed_records) * 100.0 /
        NULLIF(total_records, 0), 2
    ) AS quality_score,
    status,
    checked_at
FROM dq.check_results;