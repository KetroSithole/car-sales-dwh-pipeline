/*
Template: SQL Agent job to execute SSIS package in SSISDB catalog.
Update folder/project/package/environment names before execution.
*/

USE msdb;
GO

DECLARE @job_id UNIQUEIDENTIFIER;

EXEC msdb.dbo.sp_add_job
    @job_name = N'JOB_ETL_CAR_SALES_DAILY',
    @enabled = 1,
    @description = N'Daily SSIS ETL for car sales warehouse load',
    @job_id = @job_id OUTPUT;

EXEC msdb.dbo.sp_add_jobstep
    @job_id = @job_id,
    @step_name = N'Run SSIS Package',
    @subsystem = N'SSIS',
    @command = N'/ISSERVER "\SSISDB\CarSales\CarSalesETL\PKG_Master_CarSales.dtsx" /SERVER "(local)" /ENVREFERENCE 1 /Par "\$Project::p_SourceFilePath";"C:\Data\Inbound\car_sales_dataset.csv" /Par "\$Project::p_FailOnDQError";False /REPORTING E',
    @retry_attempts = 1,
    @retry_interval = 5;

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'SCH_Daily_2AM',
    @enabled = 1,
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 020000;

EXEC msdb.dbo.sp_attach_schedule
    @job_id = @job_id,
    @schedule_name = N'SCH_Daily_2AM';

EXEC msdb.dbo.sp_add_jobserver
    @job_id = @job_id,
    @server_name = N'(LOCAL)';
GO