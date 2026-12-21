# MSSQL Data Warehouse

A medallion-style SQL Server data warehouse with bronze, silver, and gold layers.

## Structure

- `datasets/` - source CSV files
- `DataWarehouse/scripts/0.init/` - database and schema initialization
- `DataWarehouse/scripts/1.bronze/` - raw ingestion DDL and load procedure
- `DataWarehouse/scripts/2.silver/` - validated and standardized data
- `DataWarehouse/scripts/3.gold/` - analytics dimensions and fact views
- `DataWarehouse/tests/` - post-load data quality checks
- `docs/` - architecture and naming documentation

## Deploy

The default deployment creates missing objects without dropping the database:

```powershell
.\deploy.ps1 -Server "(local)"
```

Provide a SQL Server-visible path to CSV files when the SQL Server service cannot access the repository path:

```powershell
.\deploy.ps1 -Server "(local)" -SourceRoot "C:\data\mssql-data-warehouse"
```

Use `-ResetDatabase` only for disposable environments. It permanently drops `DataWarehouse`.

## Validation

Run after deployment in SQLCMD mode from the repository root:

```sql
:r DataWarehouse/tests/quality_checks_silver.sql
:r DataWarehouse/tests/quality_checks_gold.sql
```

The SQL procedures raise errors instead of reporting them as successful loads. Run deployments only through a role with database and bulk-load permissions.
