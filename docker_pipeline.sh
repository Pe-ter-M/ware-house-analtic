#!/bin/bash

echo "========================================="
echo "Running COMPLETE Data Warehouse Pipeline"
echo "========================================="

# Function to check command success
check_success() {
    if [ $? -eq 0 ]; then
        echo "✅ SUCCESS: $1"
    else
        echo "❌ FAILED: $1"
        exit 1
    fi
}

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL..."
sleep 5

# Step 1: Initialize database and schemas
echo "Step 1: Initializing database and schemas..."
sudo docker-compose exec postgres psql -U postgres -f /scripts/init_database.sql
check_success "Database initialization"

# Step 2: Create bronze tables
echo "Step 2: Creating bronze tables..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -f /scripts/bronze/ddl_bronze.sql
check_success "Bronze tables creation"

# Step 3: Create FIXED bronze loading function (with uppercase ERP file paths)
echo "Step 3: Creating bronze loading function..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -f /scripts/bronze/proc_load_bronze.sql
check_success "Bronze loading function creation"

# Step 4: Load ALL bronze data
echo "Step 4: Loading bronze data..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -c "SELECT bronze.load_bronze();"
check_success "Bronze data loading"

# Step 5: Verify bronze data
echo "Step 5: Verifying bronze data..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -c "
SELECT 
    'crm_cust_info' as table_name, COUNT(*) as row_count FROM bronze.crm_cust_info
    UNION ALL SELECT 'crm_prd_info', COUNT(*) FROM bronze.crm_prd_info
    UNION ALL SELECT 'crm_sales_details', COUNT(*) FROM bronze.crm_sales_details
    UNION ALL SELECT 'erp_loc_a101', COUNT(*) FROM bronze.erp_loc_a101
    UNION ALL SELECT 'erp_cust_az12', COUNT(*) FROM bronze.erp_cust_az12
    UNION ALL SELECT 'erp_px_cat_g1v2', COUNT(*) FROM bronze.erp_px_cat_g1v2;
"

# Step 6: Create silver tables
echo "Step 6: Creating silver tables..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -f /scripts/silver/ddl_silver.sql
check_success "Silver tables creation"

# Step 7: Create silver loading function
echo "Step 7: Creating silver loading function..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -f /scripts/silver/proc_load_silver.sql
check_success "Silver loading function creation"

# Step 8: Transform to silver
echo "Step 8: Transforming to silver layer..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -c "SELECT silver.load_silver();"
check_success "Silver data transformation"

# Step 9: Verify silver data
echo "Step 9: Verifying silver data..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -c "
SELECT 
    'crm_cust_info' as table_name, COUNT(*) as row_count FROM silver.crm_cust_info
    UNION ALL SELECT 'crm_prd_info', COUNT(*) FROM silver.crm_prd_info
    UNION ALL SELECT 'crm_sales_details', COUNT(*) FROM silver.crm_sales_details
    UNION ALL SELECT 'erp_loc_a101', COUNT(*) FROM silver.erp_loc_a101
    UNION ALL SELECT 'erp_cust_az12', COUNT(*) FROM silver.erp_cust_az12
    UNION ALL SELECT 'erp_px_cat_g1v2', COUNT(*) FROM silver.erp_px_cat_g1v2;
"

# Step 10: Create gold views
echo "Step 10: Creating gold views..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -f /scripts/gold/ddl_gold.sql
check_success "Gold views creation"

# Step 11: Verify gold layer and run analytics
echo "Step 11: Verifying gold layer and running analytics..."
sudo docker-compose exec postgres psql -U postgres -d datawarehouse -c "
-- Gold layer verification
SELECT '=== GOLD LAYER VERIFICATION ===' as info;
SELECT 
    'fact_sales' as view_name, COUNT(*) as row_count FROM gold.fact_sales
    UNION ALL SELECT 'dim_customers', COUNT(*) FROM gold.dim_customers
    UNION ALL SELECT 'dim_products', COUNT(*) FROM gold.dim_products;

-- Sample analytics
SELECT '=== SAMPLE ANALYTICS ===' as info;
SELECT 'Top 5 Customers by Sales:' as report;
SELECT 
    c.first_name,
    c.last_name,
    c.country,
    SUM(f.sales_amount) as total_sales,
    COUNT(*) as order_count
FROM gold.fact_sales f
JOIN gold.dim_customers c ON f.customer_key = c.customer_key
GROUP BY c.first_name, c.last_name, c.country
ORDER BY total_sales DESC
LIMIT 5;

SELECT 'Products by Category:' as report;
SELECT 
    p.category,
    COUNT(*) as product_count,
    SUM(p.cost) as total_cost
FROM gold.dim_products p
GROUP BY p.category
ORDER BY product_count DESC;
"

echo "========================================="
echo "🎉 DATA WAREHOUSE PIPELINE COMPLETED SUCCESSFULLY!"
echo "========================================="
echo ""
echo "📊 Your data warehouse is now ready with:"
echo "   - Bronze: Raw source data"
echo "   - Silver: Cleaned and transformed data" 
echo "   - Gold: Analytics-ready dimension and fact tables"
echo ""
echo "🔗 Connect to explore:"
echo "   sudo docker-compose exec postgres psql -U postgres -d datawarehouse"
echo "   SELECT * FROM gold.fact_sales LIMIT 5;"
echo "========================================="