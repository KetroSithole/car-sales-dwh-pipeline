# SSIS Project Parameter Reference

## Required Parameters

- `p_SourceFilePath` (String)
  - Example: `C:\Data\Inbound\car_sales_dataset.csv`

- `p_DB_ConnectionString` (String, Sensitive)
  - Example: `Data Source=SQLPROD01;Initial Catalog=CarSalesDW;Integrated Security=SSPI;`

- `p_BatchSize` (Int32)
  - Default: `10000`

- `p_FailOnDQError` (Boolean)
  - Default: `False`

- `p_DQIssueThreshold` (Int32)
  - Default: `0`

- `p_ArchiveFolderPath` (String)
  - Example: `C:\Data\Archive\CarSales\`

- `p_ErrorFolderPath` (String)
  - Example: `C:\Data\Error\CarSales\`

## Environment Mapping
Define values in SSISDB Environments:
- `ENV_CARSALES_DEV`
- `ENV_CARSALES_TEST`
- `ENV_CARSALES_PROD`

Bind each environment variable to matching project parameter name.