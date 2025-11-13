-- BRONZE LAYER DATA LOADING STORED PROCEDURE
-- Purpose: Load raw data from CSV files
-- Architecture: Full refresh pattern (TRUNCATE + BULK INSERT)
-- Source Systems: CRM and ERP 

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    -- VARIABLES FOR PERFORMANCE MONITORING AND TIMING
    DECLARE @start_time DATETIME,
            @end_time DATETIME,
            @batch_start_time DATETIME,
            @batch_end_time DATETIME;
    
    -- BEGIN TRY & CATCH BLOCK FOR  ERROR HANDLING
    BEGIN TRY
        -- START BATCH TIMING
        SET @batch_start_time = GETDATE();
        
        PRINT '================================================';
        PRINT 'Loading Bronze Layer';

        PRINT '------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------';

        -- TABLE 1: Load Customer Information from CRM
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  --set start time for loading time        
        PRINT '>> Truncating Table: bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;  
        
        PRINT '>> Inserting Data Into: bronze.crm_cust_info';
        BULK INSERT bronze.crm_cust_info
        FROM 'C:\sql\dwh_project\datasets\source_crm\cust_info.csv'
        WITH (
            FIRSTROW = 2,          
            FIELDTERMINATOR = ',', 
            TABLOCK                 -- Table lock for performance
        );
        
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- TABLE 2: Load Product Information from CRM
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  -- Start timing this table load
        
        PRINT '>> Truncating Table: bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;  -- Remove all existing data

        PRINT '>> Inserting Data Into: bronze.crm_prd_info';
        -- Bulk insert from CSV file
        BULK INSERT bronze.crm_prd_info
        FROM 'C:\sql\dwh_project\datasets\source_crm\prd_info.csv'
        WITH (
            FIRSTROW = 2,           -- Skip header row
            FIELDTERMINATOR = ',',  -- CSV field delimiter
            TABLOCK                 -- Performance optimization
        );
        
        SET @end_time = GETDATE();  -- End timing this table load
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- TABLE 3: Load Sales Details from CRM
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  -- Start timing this table load
        
        PRINT '>> Truncating Table: bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;  -- Remove all existing data
        
        PRINT '>> Inserting Data Into: bronze.crm_sales_details';
        -- Bulk insert from CSV file
        BULK INSERT bronze.crm_sales_details
        FROM 'C:\sql\dwh_project\datasets\source_crm\sales_details.csv'
        WITH (
            FIRSTROW = 2,           -- Skip header row
            FIELDTERMINATOR = ',',  -- CSV field delimiter
            TABLOCK                 -- Performance optimization
        );
        
        SET @end_time = GETDATE();  -- End timing this table load
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- =====================================================================
        -- SECTION 2: LOAD ERP SYSTEM TABLES
        -- =====================================================================
        PRINT '------------------------------------------------';
        PRINT 'Loading ERP Tables';
        PRINT '------------------------------------------------';
        
        -- TABLE 4: Load Location Data from ERP
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  -- Start timing this table load
        
        PRINT '>> Truncating Table: bronze.erp_loc_a101';
        TRUNCATE TABLE bronze.erp_loc_a101;  -- Remove all existing data
        
        PRINT '>> Inserting Data Into: bronze.erp_loc_a101';
        -- Bulk insert from CSV file
        BULK INSERT bronze.erp_loc_a101
        FROM 'C:\sql\dwh_project\datasets\source_erp\loc_a101.csv'
        WITH (
            FIRSTROW = 2,           -- Skip header row
            FIELDTERMINATOR = ',',  -- CSV field delimiter
            TABLOCK                 -- Performance optimization
        );
        
        SET @end_time = GETDATE();  -- End timing this table load
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- TABLE 5: Load Customer Demographics from ERP
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  -- Start timing this table load
        
        PRINT '>> Truncating Table: bronze.erp_cust_az12';
        TRUNCATE TABLE bronze.erp_cust_az12;  -- Remove all existing data
        
        PRINT '>> Inserting Data Into: bronze.erp_cust_az12';
        -- Bulk insert from CSV file
        BULK INSERT bronze.erp_cust_az12
        FROM 'C:\sql\dwh_project\datasets\source_erp\cust_az12.csv'
        WITH (
            FIRSTROW = 2,           -- Skip header row
            FIELDTERMINATOR = ',',  -- CSV field delimiter
            TABLOCK                 -- Performance optimization
        );
        
        SET @end_time = GETDATE();  -- End timing this table load
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- TABLE 6: Load Product Categories from ERP
        -- ---------------------------------------------------------
        SET @start_time = GETDATE();  -- Start timing this table load
        
        PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
        TRUNCATE TABLE bronze.erp_px_cat_g1v2;  -- Remove all existing data
        
        PRINT '>> Inserting Data Into: bronze.erp_px_cat_g1v2';
        -- Bulk insert from CSV file
        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'C:\sql\dwh_project\datasets\source_erp\px_cat_g1v2.csv'
        WITH (
            FIRSTROW = 2,           -- Skip header row
            FIELDTERMINATOR = ',',  -- CSV field delimiter
            TABLOCK                 -- Performance optimization
        );
        
        SET @end_time = GETDATE();  -- End timing this table load
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- =====================================================================
        -- BATCH COMPLETION LOGGING AND SUMMARY
        -- =====================================================================
        SET @batch_end_time = GETDATE();  -- Record batch end time
        
        PRINT '=========================================='
        PRINT 'Loading Bronze Layer is Completed';
        -- Calculate and display total duration in seconds
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '=========================================='
    
    -- =========================================================================
    -- ERROR HANDLING BLOCK
    -- =========================================================================
    END TRY
    BEGIN CATCH
        -- This block executes ONLY if an error occurs in the TRY block
        PRINT '=========================================='
        PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
        -- Display detailed error information for debugging
        PRINT 'Error Message: ' + ERROR_MESSAGE();           -- The actual error text
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR);    -- SQL Server error code
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR);      -- Error state code
        PRINT '=========================================='
        
        -- Note: The error will be logged but not re-raised
        -- In production, you might want to RAISERROR or handle differently
    END CATCH
END
-- End of stored procedure