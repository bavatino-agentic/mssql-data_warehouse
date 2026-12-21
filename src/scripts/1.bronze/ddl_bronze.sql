/*
===============================================================================
Stored Procedure: DDL Script Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables 
    if they already exist.
	  Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/

USE master;
GO

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.ddl_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '================================================';

		PRINT '------------------------------------------------';
		PRINT 'Create CRM Tables';
		PRINT '------------------------------------------------';

        -- Create bronze.crm_cust_info table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.crm_cust_info';
        IF OBJECT_ID('bronze.crm_cust_info', 'U') IS NOT NULL
            DROP TABLE bronze.crm_cust_info; 

        PRINT '>> Create Table: bronze.crm_cust_info';
        CREATE TABLE bronze.crm_cust_info (
            cst_id              INT,
            cst_key             NVARCHAR(50),
            cst_firstname       NVARCHAR(50),
            cst_lastname        NVARCHAR(50),
            cst_marital_status  NVARCHAR(50),
            cst_gndr            NVARCHAR(50),
            cst_create_date     DATETIME
        ); 
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Create bronze.crm_prd_info table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.crm_prd_info';
        IF OBJECT_ID('bronze.crm_prd_info', 'U') IS NOT NULL
            DROP TABLE bronze.crm_prd_info; 

        PRINT '>> Create Table: bronze.crm_prd_info';
        CREATE TABLE bronze.crm_prd_info (
            prd_id       INT,
            prd_key      NVARCHAR(50),
            prd_nm       NVARCHAR(50),
            prd_cost     INT,
            prd_line     NVARCHAR(50),
            prd_start_dt DATETIME,
            prd_end_dt   DATETIME
        ); 
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Create bronze.crm_sales_details table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.crm_sales_details';
        IF OBJECT_ID('bronze.crm_sales_details', 'U') IS NOT NULL
            DROP TABLE bronze.crm_sales_details; 

        PRINT '>> Create Table: bronze.crm_sales_details';
        CREATE TABLE bronze.crm_sales_details (
            sls_ord_num  NVARCHAR(50),
            sls_prd_key  NVARCHAR(50),
            sls_cust_id  INT,
            sls_order_dt INT,
            sls_ship_dt  INT,
            sls_due_dt   INT,
            sls_sales    INT,
            sls_quantity INT,
            sls_price    INT
        ); 
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
		PRINT 'Create ERP Tables';
		PRINT '------------------------------------------------';

        -- Create bronze.erp_loc table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.erp_loc';
        IF OBJECT_ID('bronze.erp_loc', 'U') IS NOT NULL
            DROP TABLE bronze.erp_loc; 

        PRINT '>> Create Table: bronze.erp_loc';
        CREATE TABLE bronze.erp_loc (
            cid    NVARCHAR(50),
            cntry  NVARCHAR(50)
        );
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

         -- Create bronze.erp_cust table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.erp_cust';
        IF OBJECT_ID('bronze.erp_cust', 'U') IS NOT NULL
            DROP TABLE bronze.erp_cust; 

        PRINT '>> Create Table: bronze.erp_cust';
        CREATE TABLE bronze.erp_cust (
            cid    NVARCHAR(50),
            bdate  DATE,
            gen    NVARCHAR(50)
        );
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

         -- Create bronze.erp_px_cat table
        SET @start_time = GETDATE();
		PRINT '>> Drop Table: bronze.erp_px_cat';
        IF OBJECT_ID('bronze.erp_px_cat', 'U') IS NOT NULL
            DROP TABLE bronze.erp_px_cat; 

        PRINT '>> Create Table: bronze.erp_px_cat';
        CREATE TABLE bronze.erp_px_cat (
            id           NVARCHAR(50),
            cat          NVARCHAR(50),
            subcat       NVARCHAR(50),
            maintenance  NVARCHAR(50)
        );
        SET @end_time = GETDATE();
        PRINT '>> Creating Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        SET @batch_end_time = GETDATE();
		PRINT '=========================================='
		PRINT 'Creating Bronze Layer is Completed';
        PRINT '  - Total Creating Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
		PRINT '=========================================='
	END TRY
	BEGIN CATCH
		PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING CREATION BRONZE LAYER'
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR(20));
		PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR(20));
		PRINT '=========================================='
		RAISERROR ('Error occurred during bronze layer creation.', 16, 1);
	END CATCH
END