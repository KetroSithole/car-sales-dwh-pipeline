CREATE TABLE ctl.etl_run_log (
    run_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_name NVARCHAR(100) NOT NULL,
    source_name NVARCHAR(200) NOT NULL,
    start_time DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
    end_time DATETIME2(3) NULL,
    status NVARCHAR(30) NOT NULL,
    error_message NVARCHAR(MAX) NULL
);
GO

CREATE TABLE ctl.etl_load_metrics (
    metric_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    run_id BIGINT NOT NULL,
    step_name NVARCHAR(100) NOT NULL,
    rows_read BIGINT NOT NULL DEFAULT 0,
    rows_inserted BIGINT NOT NULL DEFAULT 0,
    rows_updated BIGINT NOT NULL DEFAULT 0,
    rows_rejected BIGINT NOT NULL DEFAULT 0,
    metric_time DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_etl_load_metrics_run_id FOREIGN KEY (run_id)
        REFERENCES ctl.etl_run_log(run_id)
);
GO

CREATE TABLE ctl.dq_issues (
    issue_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    run_id BIGINT NULL,
    table_name NVARCHAR(200) NOT NULL,
    business_key NVARCHAR(200) NULL,
    issue_type NVARCHAR(100) NOT NULL,
    issue_detail NVARCHAR(1000) NOT NULL,
    issue_severity NVARCHAR(20) NOT NULL,
    detected_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO