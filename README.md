# MSSQL Data Warehouse

A medallion-style SQL Server data warehouse with bronze, silver, and gold layers.

## Structure

- `datasets/` - source CSV files
- `src/scripts/0.init/` - database and schema initialization
- `src/scripts/1.bronze/` - raw ingestion DDL and load procedure
- `src/scripts/2.silver/` - validated and standardized data
- `src/scripts/3.gold/` - analytics dimensions and fact views
- `src/tests/` - post-load data quality checks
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

Copy `env.example` to `.env` to configure the connection and source path for future runs:

```powershell
Copy-Item env.example .env
.\deploy.ps1
```

`.env` is ignored by Git. Integrated Windows authentication is the default; set `SQL_AUTH=sql` with `SQL_USERNAME` and `SQL_PASSWORD` for SQL authentication.

## Validation

Run after deployment in SQLCMD mode from the repository root:

```sql
:r src/tests/quality_checks_silver.sql
:r src/tests/quality_checks_gold.sql
```

The SQL procedures raise errors instead of reporting them as successful loads. Run deployments only through a role with database and bulk-load permissions.
