/*
=============================================================
Load Bronze Layer Data
=============================================================
Script Purpose:
    This script loads raw data into the Bronze layer tables
    from CSV files located in the source data directories.
    It performs the following actions:
        1. Truncates existing data in the Bronze layer tables
        2. Loads data from CSV files into the corresponding Bronze layer tables

=============================================================
*/
TRUNCATE TABLE bronze.crm_customer_info;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_crm/cust_info.csv'
INTO TABLE bronze.crm_customer_info
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



TRUNCATE TABLE bronze.crm_prd_info;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_crm/prd_info.csv'
INTO TABLE bronze.crm_prd_info
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

TRUNCATE TABLE bronze.crm_sales_details;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_crm/sales_details.csv'
INTO TABLE bronze.crm_sales_details
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

TRUNCATE TABLE bronze.erp_loc_a101;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_erp/loc_a101.csv'
INTO TABLE bronze.erp_loc_a101
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

TRUNCATE TABLE bronze.erp_cust_az12;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_erp/cust_az12.csv'
INTO TABLE bronze.erp_cust_az12
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
UPDATE bronze.erp_loc_a101
SET cntry = TRIM(REPLACE(cntry, '\r', ''));


select * from bronze.erp_cust_az12;


TRUNCATE TABLE bronze.erp_px_cat_g1v2;
LOAD DATA LOCAL INFILE
'/Users/comrade47/Developer/Data Analyst/sql/sql_bootcamp_30/_project/data_warehouse_project/datasets/source_erp/px_cat_g1v2.csv'
INTO TABLE bronze.erp_px_cat_g1v2
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
-- todo: build a stored procedure to do this load process