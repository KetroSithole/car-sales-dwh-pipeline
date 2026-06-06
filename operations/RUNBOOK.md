# Operations Runbook - Car Sales SSIS ETL

This runbook is designed for day-to-day operation by engineers who automate jobs and support production pipelines.

## 1. Daily operations checklist

1. Confirm SQL Agent job `JOB_ETL_CAR_SALES_DAILY` completed successfully.
2. Validate latest SSISDB execution status and duration.
3. Confirm latest row in `ctl.etl_run_log` is `SUCCESS`.
4. Review `ctl.dq_issues` for `HIGH` severity issues.
5. Verify record growth in `dwh.fact_car_sales` is reasonable.

## 2. Fast triage flow

1. Find failed package in SSISDB execution report.
2. Capture run identifier and task error message.
3. Check `ctl.etl_run_log.error_message`.
4. Identify category:
	 - Source file issue
	 - Data conversion issue
	 - SQL connectivity issue
	 - Data quality threshold issue
5. Fix root cause and rerun.

## 3. Restart rules

- Failure before dimension/fact load:
	- Safe to rerun `PKG_Master_CarSales.dtsx`.
- Failure after staging load but before completion:
	- Truncate `stg.car_sales_raw` and rerun end-to-end.
- Failure after partial fact load:
	- Remove fact rows for failed `run_id`, then rerun.

## 4. Operational SQL snippets

Latest runs:
```sql
SELECT TOP 20 *
FROM ctl.etl_run_log
ORDER BY run_id DESC;
```

Latest step metrics:
```sql
SELECT TOP 50 *
FROM ctl.etl_load_metrics
ORDER BY metric_id DESC;
```

Latest DQ issues:
```sql
SELECT TOP 100 *
FROM ctl.dq_issues
ORDER BY issue_id DESC;
```

Current day run summary:
```sql
SELECT
		CAST(start_time AS DATE) AS run_date,
		status,
		COUNT(1) AS runs
FROM ctl.etl_run_log
WHERE start_time >= DATEADD(DAY, -1, SYSUTCDATETIME())
GROUP BY CAST(start_time AS DATE), status
ORDER BY run_date DESC;
```

## 5. Automation guardrails

- Never hardcode source paths in package tasks.
- Use SSISDB environment variables for all environment-specific settings.
- Keep one scheduled entry point: `PKG_Master_CarSales.dtsx`.
- Alert on job failure and on DQ threshold breach.

## 6. Access model

- Runtime account: execute package + write to `stg`, `dwh`, `ctl`.
- Support account: read-only access to `ctl` and SSISDB reports.
- Release account: SSISDB deployment + controlled DDL rights.

## 7. Release checklist

1. SQL scripts applied in target environment.
2. `.ispac` deployed to SSISDB.
3. Environment bindings validated.
4. SQL Agent job enabled with correct schedule.
5. Smoke test run completed successfully.
6. Monitoring checks return expected outputs.