-- data integration step
-- for conflict data, which is the master table ? decide this one
-- data from different sources give us more enriched data
SELECT DISTINCT
    ca.cst_gndr,
    ea.gen,
    CASE 
        WHEN ca.cst_gndr != 'n/a' THEN ca.cst_gndr 
        ELSE  COALESCE(ea.gen,'n/a')
    END as integrated_gndr
FROM silver.crm_customer_info as ca
LEFT JOIN silver.erp_cust_az12 as ea
ON      ca.cst_key = ea.cid
LEFT JOIN silver.erp_loc_a101 as la
ON      ca.cst_key = la.cid;


-- create customer dimension table
CREATE VIEW gold.dim_customer AS
SELECT
    ROW_NUMBER() OVER(ORDER BY cst_id) as customer_key, -- surrogate key
    ca.cst_id as customer_id,
    ca.cst_key as customer_number,
    ca.cst_firstname as customer_firstname,
    ca.cst_lastname as customer_lastname,
    la.cntry as country,
    ca.cst_marital_status as marital_status,
        CASE 
        WHEN ca.cst_gndr != 'n/a' THEN ca.cst_gndr 
        ELSE  COALESCE(ea.gen,'n/a')
    END as gender,
    ea.birth_date as birth_date,
    ca.cst_create_date as create_date
FROM silver.crm_customer_info as ca
LEFT JOIN silver.erp_cust_az12 as ea
ON      ca.cst_key = ea.cid
LEFT JOIN silver.erp_loc_a101 as la
ON      ca.cst_key = la.cid;

SELECT * FROM gold.dim_customer LIMIT 10;
SELECT DISTINCT gender from gold.dim_customer;


-- create product dimension table
CREATE VIEW gold.dim_product AS
SELECT
    ROW_NUMBER() OVER(ORDER BY prd_start_dt, prd_id) as product_key,
    pi.prd_id as product_id,
    pi.prd_key as product_number,
    pi.prd_nm as product_name,
    pi.cat_id as category_id,
    pd.cat as category,
    pd.subcat as subcategory,
    pd.maintenance,
    pi.prd_cost as cost,
    pi.prd_line as product_line,
    pi.prd_start_dt as start_date
FROM silver.crm_prd_info as pi
LEFT JOIN silver.erp_px_cat_g1v2 as pd
ON      pi.cat_id = pd.id
WHERE prd_end_dt IS NULL -- filtering out the historical data

SELECT * FROM gold.dim_product LIMIT 10;


-- build sales fact
CREATE VIEW gold.fact_sales AS
SELECT
    s.sls_ord_num as order_number,
    -- sls_prd_key,
    -- sls_cust_id,
    p.product_key,
    c.customer_key,
    s.sls_order_dt as order_date,
    s.sls_ship_dt as shipping_date,
    s.sls_due_dt as due_date,
    s.sls_sales as sales_amount,
    s.sls_quantity as quantity,
    s.sls_price as price
FROM silver.crm_sales_details as s
LEFT JOIN gold.dim_customer as c
ON      s.sls_cust_id = c.customer_id
LEFT JOIN gold.dim_product as p
ON      s.sls_prd_key = p.product_number;

SELECT * FROM gold.fact_sales LIMIT 10;

SELECT
    MIN(order_date),
    MAX(order_date)
FROM gold.fact_sales;

SELECT
    MIN(birth_date),
    MAX(birth_date)
FROM gold.dim_customer;