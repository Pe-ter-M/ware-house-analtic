/*
===============================================================================
Bronze Layer Data Loading Function - POSTGRESQL VERSION
ONLY function definition - no tables!
===============================================================================
*/

CREATE OR REPLACE FUNCTION bronze.load_bronze()
RETURNS VOID AS $$
BEGIN
    RAISE NOTICE '================================================';
    RAISE NOTICE 'Loading Bronze Layer - All Tables';
    RAISE NOTICE '================================================';

    -- Load CRM Customer Information
    RAISE NOTICE '>> Loading bronze.crm_cust_info...';
    TRUNCATE TABLE bronze.crm_cust_info;
    COPY bronze.crm_cust_info FROM '/datasets/source_crm/cust_info.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.crm_cust_info);

    -- Load CRM Product Information
    RAISE NOTICE '>> Loading bronze.crm_prd_info...';
    TRUNCATE TABLE bronze.crm_prd_info;
    COPY bronze.crm_prd_info FROM '/datasets/source_crm/prd_info.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.crm_prd_info);

    -- Load CRM Sales Details
    RAISE NOTICE '>> Loading bronze.crm_sales_details...';
    TRUNCATE TABLE bronze.crm_sales_details;
    COPY bronze.crm_sales_details FROM '/datasets/source_crm/sales_details.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.crm_sales_details);

    -- Load ERP Location Data - UPPERCASE paths
    RAISE NOTICE '>> Loading bronze.erp_loc_a101...';
    TRUNCATE TABLE bronze.erp_loc_a101;
    COPY bronze.erp_loc_a101 FROM '/datasets/source_erp/LOC_A101.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.erp_loc_a101);

    -- Load ERP Customer Demographics - UPPERCASE paths
    RAISE NOTICE '>> Loading bronze.erp_cust_az12...';
    TRUNCATE TABLE bronze.erp_cust_az12;
    COPY bronze.erp_cust_az12 FROM '/datasets/source_erp/CUST_AZ12.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.erp_cust_az12);

    -- Load ERP Product Categories - UPPERCASE paths
    RAISE NOTICE '>> Loading bronze.erp_px_cat_g1v2...';
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;
    COPY bronze.erp_px_cat_g1v2 FROM '/datasets/source_erp/PX_CAT_G1V2.csv' WITH (FORMAT csv, HEADER true);
    RAISE NOTICE '   Loaded: % rows', (SELECT COUNT(*) FROM bronze.erp_px_cat_g1v2);

    RAISE NOTICE '================================================';
    RAISE NOTICE 'Bronze layer loading completed successfully!';
    RAISE NOTICE '================================================';
END;
$$ LANGUAGE plpgsql;