-- BRONZE LAYER DATA LOADING STORED PROCEDURE
-- Purpose: Load raw data from CSV files
-- Architecture: Full refresh pattern (TRUNCATE + BULK INSERT)
-- Source Systems: CRM and ERP 

CREATE OR REPLACE FUNCTION bronze.load_bronze()
RETURNS VOID AS $$
DECLARE
    -- VARIABLES FOR PERFORMANCE MONITORING AND TIMING
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    batch_start_time TIMESTAMP;
    batch_end_time TIMESTAMP;
    load_duration INTEGER;
    total_duration INTEGER;
BEGIN
    -- BEGIN TRY & CATCH BLOCK FOR  ERROR HANDLING
    BEGIN
        -- START BATCH TIMING
        batch_start_time := clock_timestamp();
        
        RAISE NOTICE '================================================';
        RAISE NOTICE 'Loading Bronze Layer';

        RAISE NOTICE '------------------------------------------------';
        RAISE NOTICE 'Loading CRM Tables';
        RAISE NOTICE '------------------------------------------------';

        -- TABLE 1: Load Customer Information
        -- ---------------------------------------------------------
        start_time := clock_timestamp();  --set start time for loading time        
        RAISE NOTICE '>> Truncating Table: bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;  
        
        RAISE NOTICE '>> Inserting Data Into: bronze.crm_cust_info';
        COPY bronze.crm_cust_info FROM '/sql/dwh_project/datasets/source_crm/cust_info.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp();
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '>> -------------';

        -- TABLE 2: Load Product Information
        -- ---------------------------------------------------------
        start_time := clock_timestamp();  
        
        RAISE NOTICE '>> Truncating Table: bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;  
        RAISE NOTICE '>> Inserting Data Into: bronze.crm_prd_info';
        -- Bulk insert from CSV file
        COPY bronze.crm_prd_info FROM '/sql/dwh_project/datasets/source_crm/prd_info.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp();  
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '>> -------------';

        -- TABLE 3: Load Sales Details
        -- ---------------------------------------------------------
        start_time := clock_timestamp(); 
        
        RAISE NOTICE '>> Truncating Table: bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;
        
        RAISE NOTICE '>> Inserting Data Into: bronze.crm_sales_details';
        -- Bulk insert from CSV file
        COPY bronze.crm_sales_details FROM '/sql/dwh_project/datasets/source_crm/sales_details.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp();  -- set end time
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '================================================';

        -- SECTION 2: LOAD ERP SYSTEM TABLES
        RAISE NOTICE '================================================';
        RAISE NOTICE 'Loading ERP Tables';
        
        -- TABLE 4: Load Location Data
        start_time := clock_timestamp(); 
        
        RAISE NOTICE '>> Truncating Table: bronze.erp_loc_a101';
        TRUNCATE TABLE bronze.erp_loc_a101;
        
        RAISE NOTICE '>> Inserting Data Into: bronze.erp_loc_a101';
        COPY bronze.erp_loc_a101 FROM '/sql/dwh_project/datasets/source_erp/loc_a101.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp();  
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '>> -------------';

        -- TABLE 5: Load Customer Demographics 
        start_time := clock_timestamp();  
        RAISE NOTICE '>> Truncating Table: bronze.erp_cust_az12';
        TRUNCATE TABLE bronze.erp_cust_az12;
        
        RAISE NOTICE '>> Inserting Data Into: bronze.erp_cust_az12';
        -- Bulk insert from CSV file
        COPY bronze.erp_cust_az12 FROM '/sql/dwh_project/datasets/source_erp/cust_az12.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp();  
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '>> -------------';

        -- TABLE 6: Load Product Categories
        -- ---------------------------------------------------------
        start_time := clock_timestamp();
        
        RAISE NOTICE '>> Truncating Table: bronze.erp_px_cat_g1v2';
        TRUNCATE TABLE bronze.erp_px_cat_g1v2; 
        
        RAISE NOTICE '>> Inserting Data Into: bronze.erp_px_cat_g1v2';
        COPY bronze.erp_px_cat_g1v2 FROM '/sql/dwh_project/datasets/source_erp/px_cat_g1v2.csv' WITH (FORMAT csv, HEADER true);
        
        end_time := clock_timestamp(); 
        load_duration := EXTRACT(EPOCH FROM (end_time - start_time));
        RAISE NOTICE '>> Load Duration: % seconds', load_duration;
        RAISE NOTICE '>> -------------';
        RAISE NOTICE '================================================';
        
        batch_end_time := clock_timestamp();  -- Record batch end time
        total_duration := EXTRACT(EPOCH FROM (batch_end_time - batch_start_time));
        
        RAISE NOTICE '==========================================';
        RAISE NOTICE 'Loading Bronze Layer is Completed';
        RAISE NOTICE '   - Total Load Duration: % seconds', total_duration;
        RAISE NOTICE '==========================================';
    
    -- ERROR HANDLING BLOCK
    EXCEPTION
        WHEN OTHERS THEN
        RAISE NOTICE '==========================================';
        RAISE NOTICE 'ERROR OCCURED DURING LOADING BRONZE LAYER';
        RAISE NOTICE 'Error Message: %', SQLERRM;      
        RAISE NOTICE 'Error Number: %', SQLSTATE;  
        RAISE NOTICE '==========================================';
    END;
END;
$$ LANGUAGE plpgsql;