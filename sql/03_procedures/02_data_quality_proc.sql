CREATE OR ALTER PROCEDURE ctl.usp_run_data_quality_checks
    @run_id BIGINT,
    @max_issue_threshold INT = 0,
    @fail_on_threshold BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM ctl.dq_issues WHERE run_id = @run_id;

    INSERT INTO ctl.dq_issues (run_id, table_name, business_key, issue_type, issue_detail, issue_severity)
    SELECT @run_id, 'stg.car_sales_raw', vin, 'MISSING_VIN', 'VIN is null or blank', 'HIGH'
    FROM stg.car_sales_raw
    WHERE vin IS NULL OR LTRIM(RTRIM(vin)) = '';

    INSERT INTO ctl.dq_issues (run_id, table_name, business_key, issue_type, issue_detail, issue_severity)
    SELECT @run_id, 'stg.car_sales_raw', vin, 'NEGATIVE_ODOMETER', 'Odometer is negative', 'MEDIUM'
    FROM stg.car_sales_raw
    WHERE odometer < 0;

    INSERT INTO ctl.dq_issues (run_id, table_name, business_key, issue_type, issue_detail, issue_severity)
    SELECT @run_id, 'stg.car_sales_raw', vin, 'INVALID_PRICE', 'Selling price is null or <= 0', 'HIGH'
    FROM stg.car_sales_raw
    WHERE sellingprice IS NULL OR sellingprice <= 0;

    DECLARE @issue_count INT;
    SELECT @issue_count = COUNT(1) FROM ctl.dq_issues WHERE run_id = @run_id;

    EXEC ctl.usp_log_load_metric
        @run_id = @run_id,
        @step_name = 'DQ_CHECKS',
        @rows_read = 0,
        @rows_inserted = 0,
        @rows_updated = 0,
        @rows_rejected = @issue_count;

    IF (@fail_on_threshold = 1 AND @issue_count > @max_issue_threshold)
    BEGIN
        THROW 51000, 'Data quality threshold exceeded.', 1;
    END
END;
GO