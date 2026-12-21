/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files. 
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

Parameters:
    None. 
	  This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;
===============================================================================
*/

USE master;
GO

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze
    @SourceRoot NVARCHAR(4000)
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(@SourceRoot, N'') IS NULL
        THROW 50002, 'SourceRoot is required.', 1;

	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 
	DECLARE @source_file NVARCHAR(4000);
	SET @SourceRoot = RTRIM(REPLACE(@SourceRoot, '/', '\'));
	IF RIGHT(@SourceRoot, 1) != '\'
		SET @SourceRoot += '\';
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '================================================';

		PRINT '------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------------------------';

		-- Loading bronze.crm_cust_info
		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_cust_info';
		TRUNCATE TABLE bronze.crm_cust_info;

		PRINT '>> Inserting Data Into: bronze.crm_cust_info';
		SET @source_file = @SourceRoot + N'source_crm\cust_info.csv';
		BULK INSERT bronze.crm_cust_info
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		-- Loading bronze.crm_prd_info
        SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_prd_info';
		TRUNCATE TABLE bronze.crm_prd_info;

		PRINT '>> Inserting Data Into: bronze.crm_prd_info';
		SET @source_file = @SourceRoot + N'source_crm\prd_info.csv';
		BULK INSERT bronze.crm_prd_info
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		-- Loading bronze.crm_sales_details
        SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_sales_details';
		TRUNCATE TABLE bronze.crm_sales_details;
		PRINT '>> Inserting Data Into: bronze.crm_sales_details';
		SET @source_file = @SourceRoot + N'source_crm\sales_details.csv';
		BULK INSERT bronze.crm_sales_details
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		PRINT '------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------------------------';
		
		-- Loading bronze.erp_loc
		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_loc';
		TRUNCATE TABLE bronze.erp_loc;
		PRINT '>> Inserting Data Into: bronze.erp_loc';
		SET @source_file = @SourceRoot + N'source_erp\loc_a101.csv';
		BULK INSERT bronze.erp_loc
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		-- Loading bronze.erp_cust
		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_cust';
		TRUNCATE TABLE bronze.erp_cust;
		PRINT '>> Inserting Data Into: bronze.erp_cust';
		SET @source_file = @SourceRoot + N'source_erp\cust_az12.csv';
		BULK INSERT bronze.erp_cust
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		-- Loading bronze.erp_px_cat
		SET @start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_px_cat';
		TRUNCATE TABLE bronze.erp_px_cat;
		PRINT '>> Inserting Data Into: bronze.erp_px_cat';
		SET @source_file = @SourceRoot + N'source_erp\px_cat_g1v2.csv';
		BULK INSERT bronze.erp_px_cat
		FROM @source_file
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		PRINT '>> -------------';

		SET @batch_end_time = GETDATE();
		PRINT '=========================================='
		PRINT 'Loading Bronze Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
		PRINT '=========================================='
	END TRY
	BEGIN CATCH
		PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR(20));
		PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR(20));
		PRINT '=========================================='
		THROW;
	END CATCH
END