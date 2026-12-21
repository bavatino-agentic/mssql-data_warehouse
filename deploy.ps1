param(
    [string]$Server,
    [string]$SourceRoot,
    [switch]$ResetDatabase
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot

$envFile = Join-Path $root ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | Where-Object {
        $_ -match '^\s*[A-Za-z_][A-Za-z0-9_]*\s*='
    } | ForEach-Object {
        $name, $value = $_ -split '=', 2
        Set-Item -Path "Env:$($name.Trim())" -Value $value.Trim().Trim('"').Trim("'")
    }
}

if ([string]::IsNullOrWhiteSpace($Server)) {
    $Server = if ([string]::IsNullOrWhiteSpace($env:SQL_SERVER)) { "(local)" } else { $env:SQL_SERVER }
}

if ([string]::IsNullOrWhiteSpace($SourceRoot)) {
    $SourceRoot = if ([string]::IsNullOrWhiteSpace($env:SQL_SOURCE_ROOT)) {
        Join-Path $root "datasets"
    } else {
        $env:SQL_SOURCE_ROOT
    }
}

if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw "sqlcmd is required. Install Microsoft Command Line Utilities for SQL Server."
}

$Database = if ([string]::IsNullOrWhiteSpace($env:SQL_DATABASE)) { "DataWarehouse" } else { $env:SQL_DATABASE }
$TrustServerCertificate = if ($env:SQL_TRUST_SERVER_CERTIFICATE -match '^(1|true|yes)$') { @("-C") } else { @() }

if ($env:SQL_AUTH -eq "sql") {
    if ([string]::IsNullOrWhiteSpace($env:SQL_USERNAME) -or [string]::IsNullOrWhiteSpace($env:SQL_PASSWORD)) {
        throw "SQL_USERNAME and SQL_PASSWORD are required when SQL_AUTH=sql."
    }
    $AuthArgs = @("-U", $env:SQL_USERNAME, "-P", $env:SQL_PASSWORD)
} else {
    $AuthArgs = @("-E")
}

$ResetValue = if ($ResetDatabase) { "1" } else { "0" }

$scripts = @(
    "src\scripts\0.init\init_database.sql",
    "src\scripts\1.bronze\ddl_bronze.sql",
    "src\scripts\1.bronze\load_bronze.sql",
    "src\scripts\2.silver\ddl_silver.sql",
    "src\scripts\2.silver\load_silver.sql",
    "src\scripts\3.gold\ddl_gold.sql"
)

Write-Host "Deploying DataWarehouse to $Server"
foreach ($script in $scripts) {
    $path = Join-Path $root $script
    Write-Host "Executing $script"
    & sqlcmd -S $Server @AuthArgs @TrustServerCertificate -b -i $path -v ResetDatabase="$ResetValue"
    if ($LASTEXITCODE -ne 0) {
        throw "Deployment failed while executing $script"
    }
}

$runSql = "USE $Database; EXEC bronze.load_bronze @SourceRoot = N'$($SourceRoot.Replace("'", "''"))'; EXEC silver.load_silver;"
& sqlcmd -S $Server @AuthArgs @TrustServerCertificate -b -d $Database -Q $runSql
if ($LASTEXITCODE -ne 0) {
    throw "Data load pipeline failed"
}

Write-Host "Deployment completed successfully."
