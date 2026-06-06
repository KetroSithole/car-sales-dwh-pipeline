CREATE OR ALTER PROCEDURE ctl.usp_start_run
    @pipeline_name NVARCHAR(100),
    @source_name NVARCHAR(200),
    @run_id BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO ctl.etl_run_log (pipeline_name, source_name, status)
    VALUES (@pipeline_name, @source_name, 'RUNNING');

    SET @run_id = SCOPE_IDENTITY();
END;
GO

CREATE OR ALTER PROCEDURE ctl.usp_end_run
    @run_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE ctl.etl_run_log
    SET end_time = SYSUTCDATETIME(),
        status = 'SUCCESS',
        error_message = NULL
    WHERE run_id = @run_id;
END;
GO

CREATE OR ALTER PROCEDURE ctl.usp_fail_run
    @run_id BIGINT,
    @error_message NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE ctl.etl_run_log
    SET end_time = SYSUTCDATETIME(),
        status = 'FAILED',
        error_message = @error_message
    WHERE run_id = @run_id;
END;
GO

CREATE OR ALTER PROCEDURE ctl.usp_log_load_metric
    @run_id BIGINT,
    @step_name NVARCHAR(100),
    @rows_read BIGINT = 0,
    @rows_inserted BIGINT = 0,
    @rows_updated BIGINT = 0,
    @rows_rejected BIGINT = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO ctl.etl_load_metrics
    (
        run_id,
        step_name,
        rows_read,
        rows_inserted,
        rows_updated,
        rows_rejected
    )
    VALUES
    (
        @run_id,
        @step_name,
        @rows_read,
        @rows_inserted,
        @rows_updated,
        @rows_rejected
    );
END;
GO

CREATE OR ALTER PROCEDURE dwh.usp_load_dim_vehicle
AS
BEGIN
    SET NOCOUNT ON;

    MERGE dwh.dim_vehicle AS tgt
    USING
    (
        SELECT DISTINCT
            vin,
            [year],
            make,
            model,
            trim,
            body,
            transmission,
            color,
            interior
        FROM stg.car_sales_raw
        WHERE vin IS NOT NULL AND LTRIM(RTRIM(vin)) <> ''
    ) AS src
    ON tgt.vin = src.vin
    WHEN MATCHED THEN
        UPDATE SET
            tgt.[year] = src.[year],
            tgt.make = src.make,
            tgt.model = src.model,
            tgt.trim = src.trim,
            tgt.body = src.body,
            tgt.transmission = src.transmission,
            tgt.color = src.color,
            tgt.interior = src.interior,
            tgt.is_current = 1,
            tgt.effective_to = NULL
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (vin, [year], make, model, trim, body, transmission, color, interior)
        VALUES (src.vin, src.[year], src.make, src.model, src.trim, src.body, src.transmission, src.color, src.interior);
END;
GO

CREATE OR ALTER PROCEDURE dwh.usp_load_dim_seller
AS
BEGIN
    SET NOCOUNT ON;

    MERGE dwh.dim_seller AS tgt
    USING
    (
        SELECT DISTINCT seller AS seller_name
        FROM stg.car_sales_raw
        WHERE seller IS NOT NULL AND LTRIM(RTRIM(seller)) <> ''
    ) AS src
    ON tgt.seller_name = src.seller_name
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (seller_name) VALUES (src.seller_name);
END;
GO

CREATE OR ALTER PROCEDURE dwh.usp_load_dim_location
AS
BEGIN
    SET NOCOUNT ON;

    MERGE dwh.dim_location AS tgt
    USING
    (
        SELECT DISTINCT [state] AS state_code
        FROM stg.car_sales_raw
        WHERE [state] IS NOT NULL AND LTRIM(RTRIM([state])) <> ''
    ) AS src
    ON tgt.state_code = src.state_code
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (state_code) VALUES (src.state_code);
END;
GO

CREATE OR ALTER PROCEDURE dwh.usp_load_dim_date
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH sale_dates AS
    (
        SELECT DISTINCT CAST(saledate AS DATE) AS sale_date
        FROM stg.car_sales_raw
        WHERE saledate IS NOT NULL
    )
    INSERT INTO dwh.dim_date (date_key, calendar_date, [year], [month], [day], [quarter], month_name)
    SELECT
        CONVERT(INT, CONVERT(VARCHAR(8), sale_date, 112)) AS date_key,
        sale_date,
        YEAR(sale_date),
        MONTH(sale_date),
        DAY(sale_date),
        DATEPART(QUARTER, sale_date),
        DATENAME(MONTH, sale_date)
    FROM sale_dates sd
    WHERE NOT EXISTS (
        SELECT 1 FROM dwh.dim_date d WHERE d.calendar_date = sd.sale_date
    );
END;
GO

CREATE OR ALTER PROCEDURE dwh.usp_load_fact_car_sales
    @run_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dwh.fact_car_sales
    (
        run_id,
        sale_date_key,
        vehicle_key,
        seller_key,
        location_key,
        vehicle_condition,
        odometer,
        mmr,
        selling_price,
        price_variance
    )
    SELECT
        @run_id,
        d.date_key,
        v.vehicle_key,
        s.seller_key,
        l.location_key,
        r.[condition],
        r.odometer,
        r.mmr,
        r.sellingprice,
        r.sellingprice - r.mmr
    FROM stg.car_sales_raw r
    INNER JOIN dwh.dim_vehicle v ON r.vin = v.vin
    INNER JOIN dwh.dim_seller s ON r.seller = s.seller_name
    INNER JOIN dwh.dim_location l ON r.[state] = l.state_code
    INNER JOIN dwh.dim_date d ON CAST(r.saledate AS DATE) = d.calendar_date;
END;
GO