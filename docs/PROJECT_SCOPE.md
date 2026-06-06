# Production Scope - Car Sales SSIS Data Platform

## 1. Problem statement
Build a reliable batch ETL pipeline in SSIS that loads `car_sales_dataset.csv` into SQL Server warehouse tables for reporting and analytics.

## 2. Scope in this project
- File ingestion from a configured source path
- Typed staging table load (`stg.car_sales_raw`)
- Dimension and fact population (`dwh` schema)
- Pipeline run control and metrics (`ctl` schema)
- Data quality checks and issue capture
- SSISDB deployment model and SQL Agent job scheduling

## 3. Scope intentionally excluded
- Real-time streaming pipelines
- Dashboard/UI implementation
- Machine learning features
- Enterprise MDM workflows

## 4. Users and responsibilities
- Data engineer: owns package design, deployment, and optimization
- Support engineer: monitors runs and resolves incidents
- Analyst/BI consumer: reads data from `dwh` tables

## 5. Source data contract
Input file: `car_sales_dataset.csv`

Expected columns:
- year
- make
- model
- trim
- body
- transmission
- vin
- state
- condition
- odometer
- color
- interior
- seller
- mmr
- sellingprice
- saledate

## 6. Non-functional requirements
- Reliability: reruns are controlled and auditable
- Observability: each run has status, metrics, and errors
- Security: no hardcoded credentials; use SSIS environments
- Maintainability: modular packages and SQL procedures
- Performance: handle large file loads within agreed batch window

## 7. Automation requirements
- Parameterized package execution
- Repeatable deployment using `.ispac` and scripted process
- Daily scheduled execution through SQL Agent
- Support triage path documented in runbook

## 8. Acceptance criteria
1. ETL run can be started from SSISDB and finishes with status `SUCCESS`.
2. `ctl.etl_run_log` and `ctl.etl_load_metrics` are populated per run.
3. DQ checks log findings into `ctl.dq_issues`.
4. Fact and dimension tables are populated from staging data.
5. Job can be promoted to DEV, TEST, and PROD by environment configuration only.