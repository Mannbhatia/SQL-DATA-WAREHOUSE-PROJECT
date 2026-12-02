use master;
go

-- drop and recreate the 'DataWarehouse' database
if exists (select 1 from sys.databases where name = 'DataWarehouse')
begin
	alter database DataWarehouse set single_user with rollback immediate;
	drop database DataWarehouse;
end;
go

-- create the 'DataWarehouse' database
create database DataWarehouse;
go

use DataWarehouse;
go

-- create schemas
create schema bronze;
go

create schema silver;
go

create schema gold;
go

-------------------------------------------------------

if object_id ('bronze.crm_cust_info' , 'U') is not null 
	drop table bronze.crm_cust_info;
create table bronze.crm_cust_info (
cst_id int,
cst_key varchar(50),
cst_firstname varchar(50),
cst_lastname varchar(50),
cst_matirial_status varchar(50),
cst_gender varchar(50),
cst_create_date date
);
go

if object_id ('bronze.crm_prd_info' , 'U') is not null
	drop table bronze.crm_prd_info;
create table bronze.crm_prd_info (
prd_id int,
prd_key varchar(50),
prd_nm varchar(50),
prd_cost int,
prd_line varchar(50),
prd_start_dt datetime,
prd_end_dt datetime
);
go

if object_id ('bronze.crm_sales_details' , 'U') is not null 
	drop table bronze.crm_sales_details;
create table bronze.crm_sales_details (
sls_ord_num varchar(50),
sls_prd_key varchar(50),
sls_cust_id int,
sls_order_dt int,
sls_ship_dt int,
sls_due_dt int,
sls_sales int,
sls_quantity int,
sls_price int
);
go

if object_id ('bronze.erp_loc_a101' , 'U') is not null 
	drop table bronze.erp_loc_a101;
create table bronze.erp_loc_a101 (
cid varchar(50),
cntry varchar(50)
);
go

if object_id ('bronze.erp_cust_az12' , 'U') is not null 
	drop table bronze.erp_cust_az12;
create table bronze.erp_cust_az12 (
cid varchar(50),
bdate date,
gen varchar(50)
);
go

if object_id ('bronze.erp_px_cat_g1v2' , 'U') is not null 
	drop table bronze.erp_px_cat_g1v2;
create table bronze.erp_px_cat_g1v2 (
id varchar(50),
cat varchar(50),
subcat varchar(50),
maintenance varchar(50)
);
go

--------------------------------------------------
create or alter procedure bronze.load_bronze
as 
begin
declare @start_time datetime, @end_time datetime, @batch_start_time datetime, @batch_end_time datetime
	begin try
		set @batch_start_time = getdate();
		print '==============================================';
		print 'loading bronze layer';
		print '==============================================';

		print '------------------------------------------';
		print 'loading crm tables';
		print '------------------------------------------';

		set @start_time = getdate();
		print '>> truncating table : bronze.crm_cust_info';
		truncate table bronze.crm_cust_info;

		print '>> inserting data into : bronze.crm_cust_info';
		bulk insert bronze.crm_cust_info 
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_crm\cust_info.csv'
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		set @start_time = getdate();
		print '>> truncating table : bronze.crm_prd_info';
		truncate table bronze.crm_prd_info;

		print '>> inserting data into : bronze.crm_prd_info';
		bulk insert bronze.crm_prd_info
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_crm\prd_info.csv' 
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock 
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		set @start_time = getdate();
		print '>> truncating table : bronze.crm_sales_details';
		truncate table bronze.crm_sales_details;

		print '>> inserting data into : bronze.crm_sales_details';
		bulk insert bronze.crm_sales_details 
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_crm\sales_details.csv'
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		print '------------------------------------------';
		print 'loading erp tables';
		print '------------------------------------------';

		set @start_time = getdate();
		print '>> truncating table : bronze.erp_loc_a101';
		truncate table bronze.erp_loc_a101;

		print '>> inserting data into : bronze.erp_loc_a101';
		bulk insert bronze.erp_loc_a101 
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_erp\loc_a101.csv'
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock 
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		set @start_time = getdate();
		print '>> truncating table : bronze.erp_cust_az12';
		truncate table bronze.erp_cust_az12;

		print '>> inserting data into : bronze.erp_cust_az12';
		bulk insert bronze.erp_cust_az12 
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_erp\cust_az12.csv'
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock 
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		set @start_time = getdate();
		print '>> truncating table : bronze.erp_px_cat_g1v2';
		truncate table bronze.erp_px_cat_g1v2;

		print '>> inserting data into : bronze.erp_px_cat_g1v2';
		bulk insert bronze.erp_px_cat_g1v2 
		from 'C:\Users\user\OneDrive\Documents\sql\dwh-project\01_datasets\source_erp\px_cat_g1v2.csv'
		with (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		set @end_time = getdate();
		print '>> load duration: ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------';

		set @batch_end_time = getdate();
		print '====================================================='
		print 'loading bronze layer is completed';
		print '    - total load duration : ' + cast(datediff(second,@batch_start_time,@batch_end_time) as varchar) + ' seconds';
		print '======================================================'

	end try
	begin catch
		print '=========================================='
		print 'error occured during loading bronze layer'
		print 'error message : ' + error_message();
		print 'error line : ' + cast(error_line() as varchar);
		print 'error number : ' + cast(error_number() as varchar);
		print 'error state : ' + cast(error_state() as varchar);
		print 'error procedure : ' + error_procedure();
		print '=========================================='

	end catch
end

exec bronze.load_bronze 
