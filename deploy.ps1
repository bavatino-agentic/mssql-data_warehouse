param(
    [string]$Server = "(local)",
    [string]$SourceRoot,
    [switch]$ResetDatabase
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($SourceRoot)) {
    $SourceRoot = Join-Path $root "datasets"
}

if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw "sqlcmd is required. Install Microsoft Command Line Utilities for SQL Server."
}

$ResetValue = if ($ResetDatabase) { "1" } else { "0" }

$scripts = @(
    "DataWarehouse\scripts\0.init\init_database.sql",
    "DataWarehouse\scripts\1.bronze\ddl_bronze.sql",
    "DataWarehouse\scripts\1.bronze\load_bronze.sql",
    "DataWarehouse\scripts\2.silver\ddl_silver.sql",
    "DataWarehouse\scripts\2.silver\load_silver.sql",
    "DataWarehouse\scripts\3.gold\ddl_gold.sql"
)

Write-Host "Deploying DataWarehouse to $Server"
foreach ($script in $scripts) {
    $path = Join-Path $root $script
    Write-Host "Executing $script"
    & sqlcmd -S $Server -E -i $path -v ResetDatabase="$ResetValue"
    if ($LASTEXITCODE -ne 0) {
        throw "Deployment failed while executing $script"
    }
}

$runSql = "USE DataWarehouse; EXEC bronze.load_bronze @SourceRoot = N'$($SourceRoot.Replace("'", "''"))'; EXEC silver.load_silver;"
& sqlcmd -S $Server -E -Q $runSql
if ($LASTEXITCODE -ne 0) {
    throw "Data load pipeline failed"
}

Write-Host "Deployment completed successfully."
