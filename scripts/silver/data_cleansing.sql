-- for check for quality of data
-- check if the primary keys have duplicates, any null value in primary key columns

SELECT cst_id, count(*) as cnt
from bronze.crm_customer_info
GROUP BY
    cst_id
HAVING
    count(*) > 1
    or cst_id IS NULL

SELECT *
FROM (
        SELECT *, row_number() OVER (
                PARTITION BY
                    cst_id
                ORDER BY cst_create_date desc
            ) as flag_last
        FROM bronze.crm_customer_info
    ) as t
WHERE
    flag_last = 1
    and cst_id <> 0;

-- check for unwanted spaces
SELECT *
FROM silver.crm_customer_info
WHERE
    cst_firstname != TRIM(cst_firstname)
    OR cst_lastname != TRIM(cst_lastname);

SELECT
    cst_id,
    TRIM(cst_firstname) as cst_firstname,
    TRIM(cst_lastname) as cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
FROM (
        SELECT *, row_number() OVER (
                PARTITION BY
                    cst_id
                ORDER BY cst_create_date desc
            ) as flag_last
        FROM bronze.crm_customer_info
    ) as t
WHERE
    flag_last = 1
    and cst_id <> 0;

-- standardization and consistency (data normalization/standardization -> mapping coded values to full forms)
SELECT DISTINCT cst_gndr FROM bronze.crm_customer_info;

SELECT DISTINCT cst_marital_status FROM bronze.crm_customer_info;

SELECT
    cst_id,
    TRIM(cst_firstname) as cst_firstname,
    TRIM(cst_lastname) as cst_lastname,
    case
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        ELSE 'n/a'
    END as cst_marital_status,
    case
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female' -- avoiding lowercase and spaced data
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'n/a'
    END as cst_gndr,
    cst_create_date
FROM (
        SELECT *, row_number() OVER (
                PARTITION BY
                    cst_id
                ORDER BY cst_create_date desc
            ) as flag_last
        FROM bronze.crm_customer_info
    ) as t
WHERE
    flag_last = 1
    and cst_id <> 0;

-- check for product cost null or negative values
SELECT prd_cost
FROM bronze.crm_prd_info
WHERE
    prd_cost IS NULL
    or prd_cost < 0;

-- standardization and consistency for product lines
SELECT DISTINCT prd_line FROM bronze.crm_prd_info;

SELECT *
FROM bronze.crm_prd_info
WHERE
    prd_start_dt is NULL
    or prd_end_dt < prd_start_dt;
-- for conflicting dates make sure that end date of last product entry is smaller than start date of next one for same product

SELECT DISTINCT prd_line FROM bronze.crm_prd_info;

SELECT prd_id,
REPLACE (
        SUBSTRING(prd_key, 1, 5),
        '-',
        '_'
    ) as cat_id, -- derived column 
    SUBSTRING(prd_key, 7, LENGTH(prd_key)) as prd_key, -- derived column
    prd_nm,
    IFNULL(prd_cost, 0) as prd_cost, -- handling missing information
    CASE UPPER(TRIM(prd_line)) -- data normalization
        WHEN 'M' THEN 'Mountain'
        WHEN 'R' THEN 'Road'
        WHEN 'T' THEN 'Touring'
        WHEN 'S' THEN 'Other Sales'
        ELSE 'n/a'
    END as prd_line,
    CAST(prd_start_dt AS DATE) as prd_start_dt,
    CAST(
        CASE
            WHEN prd_end_dt < prd_start_dt
            or prd_start_dt IS NULL THEN LEAD(prd_start_dt) OVER (
                PARTITION BY
                    prd_id
                ORDER BY prd_start_dt
            ) -- getting next start date as end date if end date is less than start date or start date is null
            ELSE prd_end_dt
        END as DATE
    ) as prd_end_dt
FROM bronze.crm_prd_info

-- checking for spaces
SELECT *
FROM bronze.crm_sales_details
WHERE
    sls_ord_num != TRIM(sls_ord_num)
    OR sls_prd_key != TRIM(sls_prd_key);

SELECT *
FROM bronze.crm_sales_details
WHERE
    sls_cust_id NOT IN(
        SELECT DISTINCT
            cst_id
        FROM silver.crm_customer_info
    )
    OR sls_prd_key NOT IN(
        SELECT DISTINCT
            prd_key
        FROM silver.crm_prd_info
    );

SELECT NULLIF(sls_order_dt, 0)
FROM bronze.crm_sales_details
WHERE
    sls_order_dt IS NULL
    or sls_order_dt <= 0
    OR LENGTH(sls_order_dt) != 8
    OR sls_order_dt > 20250101
    OR sls_order_dt < 19000101

SELECT NULLIF(sls_ship_dt, 0)
FROM bronze.crm_sales_details
WHERE
    sls_ship_dt IS NULL
    or sls_ship_dt <= 0
    OR LENGTH(sls_ship_dt) != 8
    OR sls_ship_dt > 20250101
    OR sls_ship_dt < 19000101

SELECT NULLIF(sls_due_dt, 0) as sls_due_dt
FROM bronze.crm_sales_details
WHERE
    sls_due_dt IS NULL
    or sls_due_dt <= 0
    OR LENGTH(sls_due_dt) != 8
    OR sls_due_dt > 20250101
    OR sls_due_dt < 19000101;

-- check for invalid date
SELECT
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt
FROM bronze.crm_sales_details
WHERE
    sls_order_dt > sls_ship_dt
    OR sls_order_dt > sls_due_dt
    OR sls_ship_dt > sls_due_dt;

-- business rules
SELECT
    sls_sales AS sls_sales_old,
    sls_quantity,
    sls_price AS sls_price_old,
    CASE
        WHEN sls_sales IS NULL
        OR sls_sales <= 0
        OR sls_sales != sls_quantity * ABS(sls_price) THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,
    CASE
        WHEN sls_price IS NULL
        OR sls_price = 0 THEN sls_sales / NULLIF(sls_quantity, 0)
        WHEN sls_price < 0 THEN ABS(sls_price)
        ELSE sls_price
    END AS sls_price
FROM bronze.crm_sales_details
WHERE
    sls_sales IS NULL
    OR sls_sales <= 0
    OR sls_quantity IS NULL
    OR sls_quantity <= 0
    OR sls_price IS NULL
    OR sls_price <= 0
    OR sls_sales != sls_quantity * sls_price
ORDER BY
    sls_sales_old,
    sls_quantity,
    sls_price_old;

-- solution for above is to
-- either ask the source system team to fix the data quality issues at source itself
-- or handle these issues during the ETL process while loading data into silver layer
-- if sales is negative or null or zero, recalculate it as quantity * price
-- if price is zero or null, derive it as sales / quantity
-- if price is negative convert it to a positive value
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    CASE
        WHEN sls_order_dt = 0
        OR LENGTH(sls_order_dt) != 8 THEN NULL
        ELSE CAST(sls_order_dt AS DATE)
    END as sls_order_dt,
    CASE
        WHEN sls_ship_dt = 0
        OR LENGTH(sls_ship_dt) != 8 THEN NULL
        ELSE CAST(sls_ship_dt AS DATE)
    END as sls_ship_dt,
    CASE
        WHEN sls_due_dt = 0
        OR LENGTH(sls_due_dt) != 8 THEN NULL
        ELSE CAST(sls_due_dt AS DATE)
    END as sls_due_dt,
    CASE
        WHEN sls_sales IS NULL
        OR sls_sales <= 0
        OR sls_sales != sls_quantity * ABS(sls_price) THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,
    sls_quantity,
    CASE
        WHEN sls_price IS NULL
        OR sls_price = 0 THEN sls_sales / NULLIF(sls_quantity, 0)
        WHEN sls_price < 0 THEN ABS(sls_price)
        ELSE sls_price
    END AS sls_price
FROM bronze.crm_sales_details;

SELECT
    c.cid AS old_cid,
    CASE
        WHEN c.cid LIKE 'NAS%' THEN SUBSTRING(c.cid, 4)
        ELSE c.cid
    END AS cid,
    c.birth_date,
    c.gen
FROM bronze.erp_cust_az12 c
WHERE
    NOT EXISTS (
        SELECT 1
        FROM silver.crm_customer_info s
        WHERE
            s.cst_key = CASE
                WHEN c.cid LIKE 'NAS%' THEN SUBSTRING(c.cid, 4)
                ELSE c.cid
            END
    );

SELECT DISTINCT
    birth_date
FROM bronze.erp_cust_az12
WHERE
    birth_date < '1900-01-01'
    OR birth_date > CURRENT_DATE;

SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4)
        ELSE cid
    END AS cid,
    CASE
        WHEN birth_date > CURRENT_DATE THEN NULL
        ELSE birth_date
    END as birth_date,
    gen
FROM bronze.erp_cust_az12

SELECT DISTINCT gen FROM bronze.erp_cust_az12;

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


SELECT DISTINCT cntry,
    CASE 
        WHEN TRIM(cntry) = 'USA'
         OR TRIM(cntry) = 'US' THEN  'United States'
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
        ELSE  TRIM(cntry)
    END as cntry
FROM bronze.erp_loc_a101;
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



-- checking for product category data
SELECT
    id 
FROM bronze.erp_px_cat_g1v2
WHERE
    id IS NULL
    OR id = ''
    OR TRIM(id) != id;

SELECT
    cat
FROM bronze.erp_px_cat_g1v2
where cat IS NULL
    OR cat = ''
    OR TRIM(cat) != cat;

-- similar checks can be done for subcat and maintenance columns

-- data standardization and consistency
SELECT DISTINCT maintenance FROM bronze.erp_px_cat_g1v2;

SELECT
    id,
    cat,
    subcat,
    maintenance
FROM bronze.erp_px_cat_g1v2;

