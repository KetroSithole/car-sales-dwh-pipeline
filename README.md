# Car Sales ETL - SSIS Production Project

This is a practical SSIS + SQL Server ETL project built from `car_sales_dataset.csv`.
It is documented for an intermediate data engineer who wants to show strong automation, reliability, and production thinking.

## Objective
Load car sales CSV data into a SQL warehouse using a repeatable, observable, and supportable ETL design.

## Architecture at a glance
- `stg` schema: typed landing table for incoming CSV records
- `dwh` schema: dimensions + fact table for analytics
- `ctl` schema: run logs, load metrics, and data quality issues

## Why this is production-ready
- Run control: start, end, fail status per pipeline run
- Metrics: row-level load statistics for each ETL step
- Data quality checks: issue logging + threshold-based failure
- Environment separation: DEV, TEST, PROD using SSISDB environments
- Scheduling: SQL Agent job template included

## Keep it simple: project layout
- `sql/` contains database scripts only
- `ssis/` contains package build order and parameter reference
- `deployment/` contains deployment automation script
- `operations/` contains support runbook
- `docs/` contains scope and detailed package design

## Build order
1. Run `sql/01_schemas/01_create_schemas.sql`
2. Run `sql/02_tables/01_control_tables.sql`
3. Run `sql/02_tables/02_staging_and_dwh_tables.sql`
4. Run all files in `sql/03_procedures/`

## SSIS package flow
1. `PKG_00_Init_Run.dtsx`
2. `PKG_10_Extract_CSV_to_Staging.dtsx`
3. `PKG_20_Load_Dimensions.dtsx`
4. `PKG_30_Load_FactSales.dtsx`
5. `PKG_90_Data_Quality_Checks.dtsx`
6. `PKG_99_Finalize_Run.dtsx`
7. `PKG_Master_CarSales.dtsx`

Use `docs/SSIS_PACKAGE_DESIGN.md` and `ssis/packages/PKG_BUILD_ORDER.txt` while building the packages in Visual Studio SSDT.

## Automation workflow
1. Build and deploy `.ispac` to SSISDB.
2. Bind SSIS project parameters using `ssis/project_params/parameters_reference.md`.
3. Create SQL Agent job from `sql/04_agent_jobs/01_sql_agent_job_template.sql`.
4. Run smoke test with one source file.
5. Schedule daily job.

## Interview talking points
1. Idempotency strategy and restart behavior
2. DQ framework and operational triage process
3. Environment promotion strategy with parameterization
4. Metrics and logs used for SLA observability

## Next file to read
- Scope and requirements: `docs/PROJECT_SCOPE.md`
- Package implementation details: `docs/SSIS_PACKAGE_DESIGN.md`
- Operational handling: `operations/RUNBOOK.md`