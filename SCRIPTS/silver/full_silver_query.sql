use datawarehouse;
go

if object_id ('silver.crm_cust_info' , 'U') is not null 
	drop table silver.crm_cust_info;
go

create table silver.crm_cust_info (
cst_id int,
cst_key varchar(50),
cst_firstname varchar(50),
cst_lastname varchar(50),
cst_marital_status varchar(50),
cst_gndr varchar(50),
cst_create_date date,
dwh_create_date datetime2 default getdate()
);
go

if object_id ('silver.crm_prd_info' , 'U') is not null
	drop table silver.crm_prd_info;
go

create table silver.crm_prd_info (
prd_id int,
cat_id varchar(50),
prd_key varchar(50),
prd_nm varchar(50),
prd_cost int,
prd_line varchar(50),
prd_start_dt date,
prd_end_dt date,
dwh_create_date datetime2 default getdate()
);
go

if object_id ('silver.crm_sales_details' , 'U') is not null 
	drop table silver.crm_sales_details;
go

create table silver.crm_sales_details (
sls_ord_num varchar(50),
sls_prd_key varchar(50),
sls_cust_id int,
sls_order_dt date,
sls_ship_dt date,
sls_due_dt date,
sls_sales int,
sls_quantity int,
sls_price int,
dwh_create_date datetime2 default getdate()
);
go

if object_id ('silver.erp_loc_a101' , 'U') is not null 
	drop table silver.erp_loc_a101;
go

create table silver.erp_loc_a101 (
cid varchar(50),
cntry varchar(50),
dwh_create_date datetime2 default getdate()
);
go

if object_id ('silver.erp_cust_az12' , 'U') is not null 
	drop table silver.erp_cust_az12;
go

create table silver.erp_cust_az12 (
cid varchar(50),
bdate date,
gen varchar(50),
dwh_create_date datetime2 default getdate()
);
go

if object_id ('silver.erp_px_cat_g1v2' , 'U') is not null 
	drop table silver.erp_px_cat_g1v2;
go

create table silver.erp_px_cat_g1v2 (
id varchar(50),
cat varchar(50),
subcat varchar(50),
maintenance varchar(50),
dwh_create_date datetime2 default getdate()
);
go

create or alter procedure silver.load_silver as 
begin 
declare @start_time datetime, @end_time datetime, @batch_start_time datetime, @batch_end_time datetime
	begin try
		
		set @batch_start_time = getdate();
		print '==========================================';
		print 'Loading silver layer';
		print '==========================================';

		print '------------------------------------------';
		print 'loading crm tables';
		print '------------------------------------------';
	
		-- loading silver.crm_cust_info
		set @start_time = getdate();
		print '>> Truncating table : silver.crm_cust_info';
		truncate table silver.crm_cust_info;
		print '>> Inserting data into : silver.crm_cust_info';
		insert into silver.crm_cust_info (
			cst_id,
			cst_key,
			cst_firstname,
			cst_lastname,
			cst_marital_status,
			cst_gndr,
			cst_create_date
		)
		select 
		cst_id,
		cst_key,
		trim(cst_firstname) cst_firstname,
		trim(cst_lastname) cst_lastname,
		case 
			when lower(trim(cst_marital_status)) = 's' then 'Single'
			when lower(trim(cst_marital_status)) = 'm' then 'Married'
			else 'n/a'
		end as cst_marital_status, -- normalize marital status values to readable format
		case 
			when lower(trim(cst_gndr)) = 'f' then 'Female'
			when lower(trim(cst_gndr)) = 'm' then 'Male'
			else 'n/a'
		end as cst_gndr, -- normalize gender values to readable format
		cst_create_date
		from (
		select  
		*,
		row_number() over(partition by cst_id order by cst_create_date desc) as flag
		from bronze.crm_cust_info
		where cst_id is not null)t
		where flag = 1; -- select the most recent record per customer
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '-------------------'

		-- loading silver.crm_prd_info
		set @start_time = getdate();
		print '>> Truncating table : silver.crm_prd_info';
		truncate table silver.crm_prd_info;
		print '>> Inserting data into : silver.crm_prd_info';
		insert into silver.crm_prd_info (
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		select 
		prd_id,
		replace(substring(prd_key,1,5),'-','_') as cat_id, -- extract category id
		substring(prd_key,7,len(prd_key)) as prd_key,      -- extract product id
		prd_nm,
		coalesce(prd_cost,0) as prd_cost,
		case 
			when lower(trim(prd_line)) = 'm' then 'Mountain'
			when lower(trim(prd_line)) = 'r' then 'Road'
			when lower(trim(prd_line)) = 's' then 'Other Sales'
			when lower(trim(prd_line)) = 't' then 'Touring'
			else 'n/a'
		end as prd_line, -- map product line codes to descriptive values
		cast(prd_start_dt as date) as prd_start_dt,
		cast(
			lead(prd_start_dt) over(partition by prd_key order by prd_start_dt)-1 
			as date) 
		as prd_end_dt -- calculate end date as one day before the next start date
		from bronze.crm_prd_info;
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'


		-- loading silver.crm_sales_details
		set @start_time = getdate();
		print '>> Truncating table : silver.crm_sales_details';
		truncate table silver.crm_sales_details;
		print '>> Inserting data into : silver.crm_sales_details';
		insert into silver.crm_sales_details (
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
		select 
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		case 
			when sls_order_dt = 0 or len(sls_order_dt) <> 8 then NULL 
			else cast(cast(sls_order_dt as varchar) as date) 
		end as sls_order_dt,
		case 
			when sls_ship_dt = 0 or len(sls_ship_dt) <> 8 then NULL 
			else cast(cast(sls_ship_dt as varchar) as date) 
		end as sls_ship_dt,
		case 
			when sls_due_dt = 0 or len(sls_due_dt) <> 8 then NULL 
			else cast(cast(sls_due_dt as varchar) as date) 
		end as sls_due_dt,
		case 
			when sls_sales is null or sls_sales <= 0 or sls_sales != sls_quantity * abs(sls_price)
				then sls_quantity * abs(sls_price)
			else sls_sales
		end as sls_sales, -- recalculating sales if original value is missing or incorrect
		sls_quantity,
		case 
			when sls_price is null or sls_price <= 0 
				then sls_sales / nullif(sls_quantity,0) 
			else sls_price 
		end as sls_price -- derive price if original value is invalid
		from bronze.crm_sales_details;
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		print '------------------------------------------';
		print 'loading erp tables';
		print '------------------------------------------';

		-- loading silver.erp_cust_az12
		set @start_time = getdate();
		print '>> Truncating table : silver.erp_cust_az12';
		truncate table silver.erp_cust_az12;
		print '>> Inserting data into : silver.erp_cust_az12';
		insert into silver.erp_cust_az12 (
			cid,
			bdate,
			gen
		)
		select 
		case 
			when cid like 'NAS%' then substring(cid,4,len(cid)) -- Remove 'NAS' prefix if present
			else cid 
		end as cid, 
		case 
			when bdate > getdate() then NULL 
			else bdate 
		end as bdate, -- set future birthdates to null
		case 
			when upper(trim(gen)) in ('Male','M') then 'Male'
			when upper(trim(gen)) in ('Female','F') then 'Female'
			else 'n/a'
		end as gen -- Normalize gender values and handle unknown cases
		from bronze.erp_cust_az12;
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'

		-- loading silver.erp_loc_a101
		set @start_time = getdate();
		print '>> Truncating table : silver.erp_loc_a101';
		truncate table silver.erp_loc_a101;
		print '>> Inserting data into : silver.erp_loc_a101';
		insert into silver.erp_loc_a101 (
			cid,
			cntry 
		)
		select 
		replace(cid,'-','') cid,
		case 
			when upper(trim(cntry)) = 'DE' then 'Germany'
			when upper(trim(cntry)) in ('US','USA') then 'United States'
			when trim(cntry) = '' or cntry is null then 'n/a'
			else trim(cntry) 
		end as cntry
		from bronze.erp_loc_a101;
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'
 
		-- loading silver.erp_px_cat_g1v2
		set @start_time = getdate();
		print '>> Truncating table : silver.erp_px_cat_g1v2';
		truncate table silver.erp_px_cat_g1v2;
		print '>> Inserting data into : silver.erp_px_cat_g1v2';
		insert into silver.erp_px_cat_g1v2 (
			id,
			cat,
			subcat,
			maintenance
		)
		select 
		id,
		cat,
		subcat,
		maintenance 
		from bronze.erp_px_cat_g1v2;
		set @end_time = getdate();
		print '>> load duration : ' + cast(datediff(second,@start_time,@end_time) as varchar) + ' seconds';
		print '------------------'
		
		set @batch_end_time = getdate();
		print '==============================================='
		print 'loading silver layer is completed'
		print '  - total load duration : ' + cast(datediff(second, @batch_start_time, @batch_end_time) as varchar) + ' seconds';
		print '==============================================='
end try
begin catch
	print '========================================='
	print 'There is an error in this query'
	print 'error message : ' + error_message();
	print 'error line : ' + cast(error_line() as varchar);
	print 'error number : ' + cast(error_number() as varchar);
	print 'error procedure : ' + error_procedure();
	print '========================================='
end catch
end
go

exec silver.load_silver

