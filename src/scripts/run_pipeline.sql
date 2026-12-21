/*
Runs the complete medallion pipeline after all DDL procedures are installed.
Pass a server-visible source directory to bronze.load_bronze.
*/

USE DataWarehouse;
GO

DECLARE @SourceRoot NVARCHAR(4000) = N'$(SourceRoot)';

IF NULLIF(@SourceRoot, N'') IS NULL OR @SourceRoot = N'$(SourceRoot)'
    RAISERROR ('Pass a SQL Server-visible SourceRoot SQLCMD variable.', 16, 1);

BEGIN TRY
    EXEC bronze.ddl_bronze;
    EXEC bronze.load_bronze @SourceRoot = @SourceRoot;

    EXEC silver.ddl_silver;
    EXEC silver.load_silver;
END TRY
BEGIN CATCH
    RAISERROR ('Data warehouse pipeline execution failed.', 16, 1);
END CATCH;
GO
