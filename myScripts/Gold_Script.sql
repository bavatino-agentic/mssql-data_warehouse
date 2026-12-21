USE master;
GO

USE DataWarehouse;
GO

-- Create Dimension: gold.dim_customers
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

-- Create Dimension: gold.dim_products

SELECT 
        ROW_NUMBER() 
        OVER(ORDER BY p.prd_start_dt,p.prd_key) AS product_key, -- Surrogate key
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

-- Create Fact Table: gold.fact_sales
SELECT 
    ROW_NUMBER() 
        OVER(ORDER BY s.sls_order_dt) AS order_key, -- Surrogate key
    s.sls_ord_num       AS  order_code,
    i.prd_key           AS  product_key,
    c.cst_key           AS  customer_key,
    s.sls_order_dt      AS  order_date,
    s.sls_ship_dt       AS  shipping_date,
    s.sls_due_dt        AS  due_date,
    s.sls_sales         AS  sales_amount,
    s.sls_quantity      AS  quantity,
    s.sls_price         AS  price
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_cust_info c
    ON s.sls_cust_id = c.cst_id
LEFT JOIN silver.crm_prd_info i
    ON s.sls_prd_key = i.prd_key;
GO

-- COUNT NUMBER OF PRODUCT IS SOLD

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