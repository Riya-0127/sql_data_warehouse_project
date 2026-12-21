/*
===============================================================================
Store Procedure: Load Bronze Layer (Source -> bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `COPY` command to load data from csv Files to bronze tables.
Parameters:
  None.
  This stored procedure does not accept any parameters or return any values.

Usage Example:
    CALL bronze.load_bronze;

===============================================================================
*/


create or replace procedure bronze.load_bronze()
language plpgsql
as $$
	DECLARE
	    start_time TIMESTAMP;
	    end_time   TIMESTAMP;
	    batch_start_time TIMESTAMP;
	    batch_end_time   TIMESTAMP;
	begin
 		batch_start_time := clock_timestamp();
		RAISE NOTICE '================================================';
	    RAISE NOTICE 'Loading Bronze Layer';
	    RAISE NOTICE '================================================';

	--	========================CRM CUST INFO========================
	start_time := clock_timestamp();
	RAISE NOTICE '>> Truncating & Loading: bronze.crm_cust_info';
	
	TRUNCATE table bronze.crm_cust_info;
	copy bronze.crm_cust_info
	from 'C:/temp/01_datasets/source_crm/cust_info.csv'
	delimiter ','
	csv header;

	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================	

	--	========================CRM PROD INFO========================
	start_time := clock_timestamp();
	RAISE NOTICE '>> Truncating & Loading: bronze.crm_prd_info';
	
	TRUNCATE table bronze.crm_prd_info;
	copy bronze.crm_prd_info
	from 'C:/temp/01_datasets/source_crm/prd_info.csv'
	delimiter ','
	csv header;
	
	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================

	--	========================CRM SALES INFO========================
	start_time := clock_timestamp();
	RAISE NOTICE '>> Truncating & Loading: bronze.crm_sales_details';
	
	TRUNCATE table bronze.crm_sales_details;
	copy bronze.crm_sales_details
	from 'C:/temp/01_datasets/source_crm/sales_details.csv'
	delimiter ','
	csv header;
	
	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================

	--	========================ERP CUST AZ12========================
	start_time := clock_timestamp();
	RAISE NOTICE '>> Truncating & Loading: bronze.erp_cust_az12';
	
	TRUNCATE table bronze.erp_cust_az12;
	copy bronze.erp_cust_az12
	from 'C:/temp/01_datasets/source_erp/CUST_AZ12.csv'
	delimiter ','
	csv header;
	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================

	--	========================ERP LOC AZ101========================
	start_time := clock_timestamp();
	RAISE NOTICE '>> Truncating & Loading: bronze.erp_loc_a101';
	
	TRUNCATE table bronze.erp_loc_a101;
	copy bronze.erp_loc_a101
	from 'C:/temp/01_datasets/source_erp/LOC_A101.csv'
	delimiter ','
	csv header;

	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================

	--	========================ERP PX CAT========================
	start_time := clock_timestamp();	
	RAISE NOTICE '>> Truncating & Loading: bronze.erp_px_cat_g1v2';
	
	TRUNCATE table bronze.erp_px_cat_g1v2;
	copy bronze.erp_px_cat_g1v2
	from 'C:/temp/01_datasets/source_erp/PX_CAT_G1V2.csv'
	delimiter ','
	csv header;
	
	end_time := clock_timestamp();
	RAISE NOTICE '>> Load Duration: % seconds', EXTRACT(EPOCH FROM (end_time - start_time));
	--	================================================

	batch_end_time := clock_timestamp();
    RAISE NOTICE '================================================';
    RAISE NOTICE 'Bronze Load Completed in % seconds', EXTRACT(EPOCH FROM (batch_end_time - batch_start_time));
    RAISE NOTICE '================================================';
	EXCEPTION
	    WHEN OTHERS THEN
	        RAISE NOTICE '================================================';
	        RAISE NOTICE 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
	        RAISE NOTICE 'Error Message: %', SQLERRM;
	        RAISE NOTICE 'Error State: %', SQLSTATE;
	        RAISE NOTICE '================================================';
	END;
$$;
