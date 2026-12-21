/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates the DataWarehouse database when missing and ensures the
    bronze, silver, and gold schemas exist.
	
Production usage:
    Set @ResetDatabase = 1 only in a disposable environment; it drops all existing data.
*/

USE master;
GO

DECLARE @ResetDatabase BIT = 0;

IF '$(ResetDatabase)' = '1'
    SET @ResetDatabase = 1;
ELSE IF '$(ResetDatabase)' NOT IN ('', '0', '$(ResetDatabase)')
    RAISERROR ('ResetDatabase must be 0 or 1.', 16, 1);

IF @ResetDatabase = 1
BEGIN
    IF EXISTS (SELECT 1 FROM sys.databases WHERE name = N'DataWarehouse')
    BEGIN
        ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
        DROP DATABASE DataWarehouse;
    END;

    CREATE DATABASE DataWarehouse;
END;
ELSE IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = N'DataWarehouse')
BEGIN
    CREATE DATABASE DataWarehouse;
END;
GO

USE DataWarehouse;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'bronze')
    EXEC(N'CREATE SCHEMA bronze');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'silver')
    EXEC(N'CREATE SCHEMA silver');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'gold')
    EXEC(N'CREATE SCHEMA gold');
GO
