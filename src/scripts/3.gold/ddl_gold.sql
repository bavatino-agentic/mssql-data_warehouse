/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse. 
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer 
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

USE master;
GO

USE DataWarehouse;
GO

-- =============================================================================
-- Create Dimension: gold.dim_customers
-- =============================================================================

IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS 
    SELECT
        ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key, -- Surrogate key
        ci.cst_id                           AS customer_id,
        ci.cst_key                          AS customer_code,
        ci.cst_firstname                    AS first_name,
        ci.cst_lastname                     AS last_name,
        la.cntry                            AS country,
        ci.cst_marital_status               AS marital_status,
        CASE 
            WHEN ci.cst_gndr != 'n/a' 
                THEN ci.cst_gndr            -- CRM is the primary source for gender
            ELSE COALESCE(ca.gen, 'n/a')    -- Fallback to ERP data
        END                                 AS gender,
        ca.bdate                            AS birthdate,
        ci.cst_create_date                  AS create_date
    FROM silver.crm_cust_info ci
    LEFT JOIN silver.erp_cust ca
        ON ci.cst_key = ca.cid
    LEFT JOIN silver.erp_loc la
        ON ci.cst_key = la.cid;
GO

-- =============================================================================
-- Create Dimension: gold.dim_products
-- =============================================================================
IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
    SELECT 
        ROW_NUMBER() 
        OVER (ORDER BY p.prd_start_dt,p.prd_key) AS product_key, -- Surrogate key
        p.prd_id        AS product_id,
        p.prd_nm        AS product_name,
        p.prd_key       AS product_code,
        p.cat_id        AS category_id,
        c.cat           AS category,
        c.subcat        AS subcategory,
        c.maintenance   AS maintenance,
        p.prd_cost      AS product_cost,
        p.prd_line      AS product_line,
        p.prd_start_dt  AS product_start
    FROM silver.crm_prd_info p
    LEFT JOIN silver.erp_px_cat c 
        ON p.cat_id = c.id
    WHERE p.prd_end_dt IS NULL; -- FILTER OUT ALL HISTORICAL DATA

GO

-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================
IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS
SELECT 
    ROW_NUMBER() OVER (ORDER BY s.sls_order_dt, s.sls_ord_num) AS order_key,
    s.sls_ord_num       AS  order_code,
    p.product_key       AS  product_key,
    c.customer_key      AS  customer_key,
    s.sls_prd_key       AS  product_code,
    ci.cst_key          AS  customer_code,
    s.sls_order_dt      AS  order_date,
    s.sls_ship_dt       AS  shipping_date,
    s.sls_due_dt        AS  due_date,
    s.sls_sales         AS  sales_amount,
    s.sls_quantity      AS  quantity,
    s.sls_price         AS  price
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_cust_info ci
   ON s.sls_cust_id = ci.cst_id
LEFT JOIN gold.dim_customers c
   ON ci.cst_key = c.customer_code
LEFT JOIN silver.crm_prd_info pi
   ON s.sls_prd_key = pi.prd_key
LEFT JOIN gold.dim_products p
   ON pi.prd_key = p.product_code;
GO

-- =============================================================================
-- Create Product Sold Table: gold.product_sold
-- =============================================================================
IF OBJECT_ID('gold.product_sold', 'V') IS NOT NULL
    DROP VIEW gold.product_sold;
GO

CREATE VIEW gold.product_sold AS
    SELECT 
    s.product_code,
    s.customer_code,
    COUNT(s.order_code) AS number,
    s.order_date
    FROM gold.fact_sales s
    LEFT JOIN gold.dim_customers c
        ON s.customer_code = c.customer_code
    LEFT JOIN gold.dim_products p
        ON s.product_code = p.product_code
    GROUP BY s.product_code,s.customer_code, s.order_date;
GO

-- =============================================================================
-- Create Total Order Table: total_orders_by_date
-- =============================================================================

IF OBJECT_ID('gold.total_orders_by_date', 'V') IS NOT NULL
    DROP VIEW gold.total_orders_by_date;
GO

CREATE VIEW gold.total_orders_by_date AS
SELECT
    s.order_date,
    COUNT(s.order_code) AS number 
    FROM gold.fact_sales s 
GROUP BY s.order_date;
GO