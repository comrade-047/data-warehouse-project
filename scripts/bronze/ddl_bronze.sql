/*
=============================================================
Create Bronze Layer Tables
=============================================================
Script Purpose:
    This script defines the Bronze layer tables used for raw data ingestion
    from CRM and ERP source systems.
    It performs the following actions:
        1. Defines the Bronze layer tables used for raw data ingestion
           from CRM and ERP source systems

=============================================================
*/

CREATE TABLE IF NOT EXISTS bronze.crm_customer_info(
	cst_id INT,
    cst_key NVARCHAR(50),
    cst_firstname NVARCHAR(50),
    cst_lastname NVARCHAR(50),
    cst_marital_status NVARCHAR(50),
    cst_gndr NVARCHAR(50),
    cst_create_date DATE
);


CREATE TABLE IF NOT EXISTS bronze.crm_prd_info(
	prd_id INT,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATETIME,
    prd_end_dt   DATETIME
);

CREATE TABLE IF NOT EXISTS bronze.crm_sales_details(
	sls_ord_num  VARCHAR(50),
    sls_prd_key  VARCHAR(50),
    sls_cust_id  INT,
    sls_order_dt INT,
    sls_ship_dt  INT,
    sls_due_dt   INT,
    sls_sales    INT,
    sls_quantity INT,
    sls_price    INT
);


CREATE TABLE IF NOT EXISTS bronze.erp_loc_a101(
	cid VARCHAR(50),
    cntry VARCHAR(50)
);


CREATE TABLE IF NOT EXISTS bronze.erp_cust_az12(
	cid VARCHAR(50),
    birth_date DATE,
    gen VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS bronze.erp_px_cat_g1v2(
	id           VARCHAR(50),
    cat          VARCHAR(50),
    subcat       VARCHAR(50),
    maintenance  VARCHAR(50)
);

