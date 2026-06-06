# SSIS Package Design Guide

This guide is written for intermediate data engineers who want clear implementation steps and strong automation practices.

## 1. Package sequence

1. `PKG_00_Init_Run.dtsx`
2. `PKG_10_Extract_CSV_to_Staging.dtsx`
3. `PKG_20_Load_Dimensions.dtsx`
4. `PKG_30_Load_FactSales.dtsx`
5. `PKG_90_Data_Quality_Checks.dtsx`
6. `PKG_99_Finalize_Run.dtsx`
7. `PKG_Master_CarSales.dtsx`

Build and orchestrate exactly in this order.

## 2. Shared project setup (do this first)

1. Create one SSIS project using Project Deployment Model.
2. Add one OLE DB connection manager and parameterize with `p_DB_ConnectionString`.
3. Add one Flat File connection manager and parameterize with `p_SourceFilePath`.
4. Add package variable `User::RunId` (Int64) and propagate from init package to downstream packages.
5. Configure package logging through SSISDB (Performance in normal runs, Verbose in debug).

## 3. Package-level design

### `PKG_00_Init_Run.dtsx`
- Control Flow:
	- Execute SQL Task: `ctl.usp_start_run`
	- Output parameter: set `User::RunId`
- Validation:
	- Fail if `RunId` is null or <= 0

### `PKG_10_Extract_CSV_to_Staging.dtsx`
- Control Flow:
	- Execute SQL Task: `TRUNCATE TABLE stg.car_sales_raw`
	- Data Flow Task: CSV to staging
	- Execute SQL Task: `ctl.usp_log_load_metric`
- Data Flow:
	- Flat File Source
	- Data Conversion (types for numeric/date columns)
	- Conditional Split (optional: route hard-fail rows)
	- OLE DB Destination: `stg.car_sales_raw`
	- Error output path: load rejects into `ctl.dq_issues`

### `PKG_20_Load_Dimensions.dtsx`
- Execute SQL Tasks in order:
	1. `dwh.usp_load_dim_vehicle`
	2. `dwh.usp_load_dim_seller`
	3. `dwh.usp_load_dim_location`
	4. `dwh.usp_load_dim_date`

### `PKG_30_Load_FactSales.dtsx`
- Execute SQL Task:
	- `dwh.usp_load_fact_car_sales @run_id = ?`
- Parameter mapping:
	- `User::RunId` -> `@run_id`

### `PKG_90_Data_Quality_Checks.dtsx`
- Execute SQL Task:
	- `ctl.usp_run_data_quality_checks`
- Pass:
	- `@run_id` from `User::RunId`
	- threshold parameter(s) from project parameters
- Behavior:
	- Fail package when threshold exceeded and `p_FailOnDQError = True`

### `PKG_99_Finalize_Run.dtsx`
- Success path:
	- Execute SQL Task: `ctl.usp_end_run`
- Error path:
	- `OnError` event handler calls `ctl.usp_fail_run`

### `PKG_Master_CarSales.dtsx`
- Only orchestration logic.
- Add Execute Package Task per child package.
- Use precedence constraints for strict sequence.
- Stop-on-failure behavior is recommended.

## 4. Project parameters

- `p_SourceFilePath` (String)
- `p_DB_ConnectionString` (String, Sensitive)
- `p_BatchSize` (Int32, default `10000`)
- `p_FailOnDQError` (Boolean, default `False`)
- `p_DQIssueThreshold` (Int32, default `0`)
- `p_ArchiveFolderPath` (String)
- `p_ErrorFolderPath` (String)

Reference: `ssis/project_params/parameters_reference.md`

## 5. Error handling standard

- Data conversion errors should be redirected, not silently dropped.
- All package failures must update `ctl.etl_run_log` via `ctl.usp_fail_run`.
- Store meaningful task-level error text for support triage.

## 6. Automation standard

- No hardcoded paths or connection strings.
- Deployment must be done through `.ispac` publish + environment bindings.
- Scheduling must run from SQL Agent using SSIS Catalog execution.

## 7. Naming standard

- Package: `PKG_<order>_<purpose>.dtsx`
- Procedure: `<schema>.usp_<action>_<object>`
- Job: `JOB_ETL_CAR_SALES_DAILY`

## 8. Done definition

Package implementation is complete when:
1. Manual run succeeds in SSISDB.
2. Daily schedule succeeds from SQL Agent.
3. `ctl` logs show run, metrics, and DQ outcomes.
4. Rerun after failure does not corrupt target data.