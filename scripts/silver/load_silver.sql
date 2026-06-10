INSERT INTO silver.crm_customer_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
)
SELECT
    cst_id,
    cst_key,
    TRIM(cst_firstname) as cst_firstname,
    TRIM(cst_lastname) as cst_lastname,
    case WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
         WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
         ELSE 'n/a'
    END as cst_marital_status,
    case WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female' -- avoiding lowercase and spaced data
         WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
         ELSE 'n/a'
    END as cst_gndr,

    cst_create_date
FROM (
    SELECT
        *,
        row_number() OVER(PARTITION BY cst_id ORDER BY cst_create_date desc) as flag_last
    FROM bronze.crm_customer_info
) as t
WHERE flag_last = 1 and cst_id <> 0;

-- check for data validation and consistency
SELECT
    cst_id,
    count(*) as cnt
from silver.crm_customer_info
GROUP BY cst_id
HAVING count(*) > 1 or cst_id IS NULL;

SELECT
    *
FROM silver.crm_customer_info
WHERE cst_firstname != TRIM(cst_firstname) OR cst_lastname != TRIM(cst_lastname);

SELECT * FROM silver.crm_customer_info;




DROP TABLE silver.crm_prd_info;
CREATE TABLE IF NOT EXISTS silver.crm_prd_info(
	prd_id INT,
    cat_id VARCHAR(50),
    prd_key VARCHAR(50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt   DATE,
    dwh_create_date DATETIME DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO silver.crm_prd_info (
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT
    prd_id,
    REPLACE(SUBSTRING(prd_key,1,5),'-','_') as cat_id, -- derived column 
    SUBSTRING(prd_key,7,LENGTH(prd_key)) as prd_key, -- derived column
    prd_nm,
    IFNULL(prd_cost,0) as prd_cost, -- handling missing information
    CASE UPPER(TRIM(prd_line)) -- data normalization
        WHEN 'M' THEN  'Mountain'
        WHEN 'R' THEN  'Road'
        WHEN 'T' THEN  'Touring'
        WHEN 'S' THEN  'Other Sales'
        ELSE  'n/a'
    END as prd_line,
    CAST(prd_start_dt AS DATE) as prd_start_dt,
    CAST(
        LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)
        AS DATE
    ) AS prd_end_dt
FROM bronze.crm_prd_info;

SELECT * FROM silver.crm_prd_info;


DROP TABLE IF EXISTS silver.crm_sales_details;
CREATE TABLE IF NOT EXISTS silver.crm_sales_details(
    sls_ord_num  VARCHAR(50),
    sls_prd_key  VARCHAR(50),
    sls_cust_id  INT,
    sls_order_dt DATE,
    sls_ship_dt  DATE,
    sls_due_dt   DATE,
    sls_sales    INT,
    sls_quantity INT,
    sls_price    INT,
    dwh_create_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO silver.crm_sales_details (
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    CASE 
        WHEN sls_order_dt = 0 OR LENGTH(sls_order_dt) != 8 THEN NULL 
        ELSE  CAST(sls_order_dt AS DATE)
    END as sls_order_dt,
    CASE 
        WHEN sls_ship_dt = 0 OR LENGTH(sls_ship_dt) != 8 THEN NULL 
        ELSE  CAST(sls_ship_dt AS DATE)
    END as sls_ship_dt,
    CASE 
        WHEN sls_due_dt = 0 OR LENGTH(sls_due_dt) != 8 THEN NULL 
        ELSE  CAST(sls_due_dt AS DATE)
    END as sls_due_dt,
    CASE 
        WHEN sls_sales IS NULL
          OR sls_sales <= 0
          OR sls_sales != sls_quantity * ABS(sls_price)
        THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,
    sls_quantity,
    CASE 
        WHEN sls_price IS NULL OR sls_price = 0
        THEN sls_sales / NULLIF(sls_quantity, 0)
        WHEN sls_price < 0
        THEN ABS(sls_price)
        ELSE sls_price
    END AS sls_price
FROM bronze.crm_sales_details;

SELECT * FROM silver.crm_sales_details;



INSERT INTO silver.erp_cust_az12(
    cid,
    birth_date,
    gen
)
SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4)
        ELSE cid
    END AS cid,
    CASE
        WHEN birth_date > CURRENT_DATE THEN NULL
        ELSE birth_date
    END AS birth_date,
    CASE
        WHEN gen IS NULL THEN 'n/a'
        WHEN UPPER(TRIM(LEFT(gen, 1))) = 'M' THEN 'Male'
        WHEN UPPER(TRIM(LEFT(gen, 1))) = 'F' THEN 'Female'
        ELSE 'n/a'
    END
FROM bronze.erp_cust_az12;

SELECT * FROM silver.erp_cust_az12;

INSERT INTO silver.erp_loc_a101(
    cid,
    cntry
)
SELECT
    REPLACE(cid,'-','') as cid,
    CASE 
        WHEN TRIM(cntry) = 'USA'
         OR TRIM(cntry) = 'US' THEN  'United States'
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
        ELSE  TRIM(cntry)
    END as cntry
FROM bronze.erp_loc_a101;

SELECT * FROM silver.erp_loc_a101;


INSERT INTO silver.erp_px_cat_g1v2(
    id,
    cat,
    subcat,
    maintenance
)
SELECT
    id,
    cat,
    subcat,
    maintenance
FROM bronze.erp_px_cat_g1v2;



-- todo : truncate and load with data cleansing steps
--      implement stored procedure for the load process: 