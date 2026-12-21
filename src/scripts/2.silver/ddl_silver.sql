/*
===============================================================================
Stored Procedure: DDL Script Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables 
    if they already exist.
	  Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/

USE master;
GO

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.ddl_silver AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 
    BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

		PRINT '------------------------------------------------';
		PRINT 'Create CRM Tables';
		PRINT '------------------------------------------------';

        -- Create silver.crm_cust_info table
        SET @start_time = GETDATE();

        PRINT '>> DROP Table: silver.crm_cust_info'
        IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
            DROP TABLE silver.crm_cust_info; 
        
        PRINT '>> CREATE Table: silver.crm_cust_info'
        CREATE TABLE silver.crm_cust_info (
            cst_id             INT,
            cst_key            NVARCHAR(50),
            cst_firstname      NVARCHAR(50),
            cst_lastname       NVARCHAR(50),
            cst_marital_status NVARCHAR(50),
            cst_gndr           NVARCHAR(50),
            cst_create_date    DATE,
            dwh_create_date    DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Create silver.crm_prd_info table
        SET @start_time = GETDATE()

        PRINT '>> DROP Table: silver.crm_prd_info'
        IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
            DROP TABLE silver.crm_prd_info; 

        PRINT '>> CREATE Table: silver.crm_prd_info'
        CREATE TABLE silver.crm_prd_info (
            prd_id          INT,
            cat_id          NVARCHAR(50),
            prd_key         NVARCHAR(50),
            prd_nm          NVARCHAR(50),
            prd_cost        INT,
            prd_line        NVARCHAR(50),
            prd_start_dt    DATE,
            prd_end_dt      DATE,
            dwh_create_date DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        
        -- Create silver.crm_sales_details table
        SET @start_time = GETDATE()

        PRINT '>> DROP Table: silver.crm_sales_details'
        IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
            DROP TABLE silver.crm_sales_details; 

        PRINT '>> CREATE Table: silver.crm_sales_details'
        CREATE TABLE silver.crm_sales_details (
            sls_ord_num     NVARCHAR(50),
            sls_prd_key     NVARCHAR(50),
            sls_cust_id     INT,
            sls_order_dt    DATE,
            sls_ship_dt     DATE,
            sls_due_dt      DATE,
            sls_sales       INT,
            sls_quantity    INT,
            sls_price       INT,
            dwh_create_date DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
		PRINT 'Create ERP Tables';
		PRINT '------------------------------------------------';

        -- Create silver.erp_loc table
        SET @start_time = GETDATE()

        PRINT '>> DROP Table: silver.erp_loc'
        IF OBJECT_ID('silver.erp_loc', 'U') IS NOT NULL
            DROP TABLE silver.erp_loc; 

        PRINT '>> CREATE Table: silver.erp_loc'
        CREATE TABLE silver.erp_loc (
            cid             NVARCHAR(50),
            cntry           NVARCHAR(50),
            dwh_create_date DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Create silver.erp_cust table
        SET @start_time = GETDATE()

        PRINT '>> DROP Table: silver.erp_cust'
        IF OBJECT_ID('silver.erp_cust', 'U') IS NOT NULL
            DROP TABLE silver.erp_cust; 

        PRINT '>> CREATE Table: silver.erp_cust'
        CREATE TABLE silver.erp_cust (
            cid             NVARCHAR(50),
            bdate           DATE,
            gen             NVARCHAR(50),
            dwh_create_date DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        
        -- Create silver.erp_px_cat table
        SET @start_time = GETDATE()

        PRINT '>> DROP Table: silver.erp_px_cat'
        IF OBJECT_ID('silver.erp_px_cat', 'U') IS NOT NULL
            DROP TABLE silver.erp_px_cat; 

        PRINT '>> CREATE Table: silver.erp_px_cat'
        CREATE TABLE silver.erp_px_cat (
            id              NVARCHAR(50),
            cat             NVARCHAR(50),
            subcat          NVARCHAR(50),
            maintenance     NVARCHAR(50),
            dwh_create_date DATETIME2 DEFAULT GETDATE()
        ); 

        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        SET @batch_end_time = GETDATE();
		PRINT '=========================================='
		PRINT 'Creating Silver Layer is Completed';
        PRINT '   - Total Creating Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
		PRINT '=========================================='
		
	END TRY
	BEGIN CATCH
		PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING CREATION SILVER LAYER'
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR(20));
		PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR(20));
		PRINT '=========================================='
		RAISERROR ('Error occurred during silver layer creation.', 16, 1);
	END CATCH
END