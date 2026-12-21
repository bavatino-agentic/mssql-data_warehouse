USE master;
GO

USE DataWarehouse;
GO

/*
EXEC bronze.ddl_bronze;
EXEC bronze.load_bronze;

EXEC silver.ddl_silver;
EXEC silver.load_silver;
*/

/* ----------------- */
SELECT cst_id,
COUNT(*) AS result
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

SELECT cst_id, cst_firstname, cst_lastname,
COUNT(*) AS result
FROM bronze.crm_cust_info
GROUP BY cst_id, cst_firstname, cst_lastname
HAVING cst_id IS NULL OR cst_firstname IS NULL AND cst_lastname IS NULL;

GO

SELECT
cst_id,
cst_key,
cst_firstname,
cst_lastname,
CASE 
	UPPER(TRIM(cst_marital_status)) WHEN N'S' THEN N'Single' WHEN N'M' THEN N'Married' ELSE N'n/a'
END AS cst_marital_status,
CASE
    WHEN cst_gndr = 'M' THEN 'MALE'
    WHEN cst_gndr = 'F' THEN 'FEMALE'
    ELSE 'n/a'
END AS cst_gndr
FROM
(
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
FROM bronze.crm_cust_info
WHERE cst_id IS NOT NULL OR (cst_firstname IS NOT NULL AND cst_lastname IS NOT NULL)
) t
WHERE flag_last = 1

/*-------------*/
SELECT
sls_ord_num,
sls_prd_key,
sls_cust_id,
sls_order_dt,
sls_ship_dt,
sls_due_dt,
sls_sales,
sls_quantity,
sls_price
FROM silver.crm_sales_details 
ORDER BY sls_ord_num DESC
GO

/*--------------*/
SELECT
cid,
bdate,
gen
FROM silver.erp_cust WHERE bdate IS NULL
GO

/*-----------*/
SELECT * FROM bronze.erp_loc_a101

SELECT DISTINCT
cntry,
CASE 
	WHEN UPPER(TRIM(cntry)) = '' OR cntry IS NULL THEN 'n/a'
	WHEN UPPER(TRIM(cntry)) = 'DE' THEN 'Genmany'
	WHEN UPPER(TRIM(cntry)) IN ('US', 'USA') THEN 'United States'
	ELSE cntry
END AS cntry
FROM bronze.erp_loc_a101 

SELECT 
REPLACE (cid,'-','') as cid,
CASE 
	WHEN UPPER(TRIM(cntry)) = '' OR cntry IS NULL THEN 'n/a'
	WHEN UPPER(TRIM(cntry)) = 'DE' THEN 'Genmany'
	WHEN UPPER(TRIM(cntry)) IN ('US', 'USA') THEN 'United States'
	ELSE cntry
END AS cntry
FROM bronze.erp_loc_a101 

SELECT * FROM silver.erp_loc

/*----------------*/

SELECT * FROM bronze.crm_prd_info

SELECT * FROM bronze.erp_px_cat

SELECT * FROM silver.crm_prd_info

SELECT * FROM silver.erp_px_cat

SELECT * FROM silver.erp_cust

SELECT cid, bdate,
COUNT(*) AS result
FROM silver.erp_cust
WHERE bdate IS NULL
GROUP BY cid, bdate;

SELECT cat_id FROM silver.crm_prd_info

SELECT DISTINCT 
maintenance
FROM bronze.erp_px_cat_g1v2
WHERE maintenance IS NULL OR TRIM(maintenance) = ''

SELECT * FROM silver.erp_px_cat

SELECT DISTINCT 
    ci.cst_gndr,  
    ca.gen, 
	CASE 
		WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
		ELSE COALESCE(ca.gen, 'n/a')
	END as new_gender
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust ca ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc lo ON ci.cst_key = lo.cid
ORDER BY 1,2

SELECT * FROM gold.dim_customers

----------- TEST-------------
SELECT * 
FROM gold.fact_sales s
LEFT JOIN gold.dim_customers c
    ON s.customer_code = c.customer_code
LEFT JOIN gold.dim_products p
    ON s.product_code = p.product_code;
GO


SELECT * FROM gold.total_orders_by_date ORDER BY order_date DESC;
GO

SELECT TOP 1
sls_cust_id,
sum(sls_sales) as sales
FROM bronze.crm_sales_details
GROUP BY sls_cust_id
ORDER BY sales DESC
;