/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    This script performs various quality checks for data consistency, accuracy,
    and standardization across the 'silver' layer. It includes checks for:
    - Null or duplicate primary keys.
    - Unwanted spaces in string fields.
    - Data standardization and consistency.
    - Invalid date ranges and orders.
    - Data consistency between related fields.

Usage Notes:
    - Run these checks after data loading Silver Layer.
    - Investigate and resolve any discrepancies found during the checks.
===============================================================================
*/


--==================================================
-- table crm_cust_info (bronze and silver both)
--==================================================

-- checks for nulls and duplicates in primary key 
select 
cst_id,
count(*) 
from bronze.crm_cust_info
group by cst_id 
having count(*) > 1 or cst_id is null

-- check from unwanted spaces 
select cst_firstname 
from bronze.crm_cust_info
where cst_firstname != trim(cst_firstname)

-- check from unwanted spaces 
select cst_lastname 
from bronze.crm_cust_info
where cst_lastname != trim(cst_lastname)

-- check from unwanted spaces 
select cst_gndr
from bronze.crm_cust_info
where cst_gndr != trim(cst_gndr)

-- check from unwanted spaces 
select cst_marital_status
from bronze.crm_cust_info
where cst_marital_status != trim(cst_marital_status)

-- data standardization and consistency
select distinct cst_gndr from bronze.crm_cust_info

-- data standardization and consistency
select distinct cst_marital_status from bronze.crm_cust_info

-- checks for nulls and duplicates in primary key 
select 
cst_id,
count(*) 
from silver.crm_cust_info
group by cst_id 
having count(*) > 1 or cst_id is null

-- check from unwanted spaces 
select cst_firstname 
from silver.crm_cust_info
where cst_firstname != trim(cst_firstname)

-- check from unwanted spaces 
select cst_lastname 
from silver.crm_cust_info
where cst_lastname != trim(cst_lastname)

-- check from unwanted spaces 
select cst_gndr
from silver.crm_cust_info
where cst_gndr != trim(cst_gndr)

-- check from unwanted spaces 
select cst_marital_status
from silver.crm_cust_info
where cst_marital_status != trim(cst_marital_status)

-- data standardization and consistency
select distinct cst_gndr from silver.crm_cust_info

-- data standardization and consistency
select distinct cst_marital_status from silver.crm_cust_info

select * from silver.crm_cust_info

--============================================================
-- table crm_prd_info (bronze and silver both)
--=============================================================

-- checks for nulls and duplicates in primary key 
select 
prd_id,
count(*) 
from bronze.crm_prd_info
group by prd_id 
having count(*) > 1 or prd_id is null

-- check from unwanted spaces 
select prd_nm 
from bronze.crm_prd_info
where prd_nm != trim(prd_nm)

-- checking for nulls and negative numbers 
select prd_cost
from bronze.crm_prd_info
where prd_cost <= 0 or prd_cost is NULL

-- data standardization and consistency 
select distinct prd_line from bronze.crm_prd_info

-- check for invalid date orders 
select * 
from bronze.crm_prd_info 
where prd_end_dt < prd_start_dt

-- checking consistancy of invalid end dates
select *,
lead(prd_start_dt) over(partition by prd_key order by prd_start_dt)-1 prd_end_dt2
from bronze.crm_prd_info
where prd_key in ('AC-HE-HL-U509-R' ,'AC-HE-HL-U509-B')

-- checks for nulls and duplicates in primary key 
select 
prd_id,
count(*) 
from silver.crm_prd_info
group by prd_id 
having count(*) > 1 or prd_id is null

-- check from unwanted spaces 
select prd_nm 
from silver.crm_prd_info
where prd_nm != trim(prd_nm)

-- checking for nulls and negative numbers 
select prd_cost
from silver.crm_prd_info
where prd_cost < 0 or prd_cost is NULL

-- data standardization and consistency 
select distinct prd_line from silver.crm_prd_info

-- check for invalid date orders 
select * 
from silver.crm_prd_info 
where prd_end_dt < prd_start_dt

select * from silver.crm_cust_info

--============================================================
-- table crm_sales_details (bronze and silver both)
--============================================================

-- check for unwanted spaces
select * from bronze.crm_sales_details
where sls_ord_num <> trim(sls_ord_num)

-- checking integrity of sls_prd_key
select * from bronze.crm_sales_details
where sls_prd_key not in (
select prd_key from silver.crm_prd_info)

-- checking integrity of sls_cust_id
select * from bronze.crm_sales_details
where sls_cust_id not in (
select cst_id from silver.crm_cust_info)

-- checking for invalid dates 
select nullif(sls_order_dt,0) sls_order_dt
from bronze.crm_sales_details
where sls_order_dt <= 0 
or len(sls_order_dt) <> 8 
or sls_order_dt > 20500101 
or sls_order_dt < 19000101

-- checking for invalid dates 
select nullif(sls_ship_dt,0) sls_ship_dt
from bronze.crm_sales_details
where sls_ship_dt <= 0 
or len(sls_ship_dt) <> 8 
or sls_ship_dt > 20500101 
or sls_ship_dt < 19000101


-- checking for invalid dates 
select nullif(sls_due_dt,0) sls_due_dt
from bronze.crm_sales_details
where sls_due_dt <= 0 
or len(sls_due_dt) <> 8 
or sls_due_dt > 20500101 
or sls_due_dt < 19000101

-- check for invalid date orders
select * from bronze.crm_sales_details
where sls_order_dt > sls_ship_dt or sls_order_dt > sls_due_dt

-- sales = quantity * price 
-- negative, nulls, zero are nor allowed

select distinct
sls_sales,
sls_quantity,
sls_price 
from bronze.crm_sales_details 
where sls_sales <> sls_quantity * sls_price 
or sls_sales is null or sls_quantity is null or sls_price is null 
or sls_sales <= 0 or sls_quantity <= 0 or sls_price <= 0
order by sls_sales,sls_quantity,sls_price

-- check for unwanted spaces
select * from silver.crm_sales_details
where sls_ord_num <> trim(sls_ord_num)

-- checking integrity of sls_prd_key
select * from silver.crm_sales_details
where sls_prd_key not in (
select prd_key from silver.crm_prd_info)

-- checking integrity of sls_cust_id
select * from silver.crm_sales_details
where sls_cust_id not in (
select cst_id from silver.crm_cust_info)

-- check for invalid date orders
select * from silver.crm_sales_details
where sls_order_dt > sls_ship_dt or sls_order_dt > sls_due_dt

-- sales = quantity * price 
-- negative, nulls, zero are nor allowed

select distinct
sls_sales,
sls_quantity,
sls_price 
from silver.crm_sales_details 
where sls_sales <> sls_quantity * sls_price 
or sls_sales is null or sls_quantity is null or sls_price is null 
or sls_sales <= 0 or sls_quantity <= 0 or sls_price <= 0
order by sls_sales,sls_quantity,sls_price

select * from silver.crm_sales_details

--============================================================
-- table erp_cust_az12 (bronze and silver both)
--============================================================

-- data normalization and checking matching key
select 
cid,
case 
	when cid like 'NAS%' then substring(cid,4,len(cid))
	else cid 
end as cid,
bdate,
gen 
from bronze.erp_cust_az12
where case 
	when cid like 'NAS%' then substring(cid,4,len(cid))
	else cid 
end not in (select distinct cst_key from silver.crm_cust_info)

 -- identify out-of-range dates 
 select distinct 
 bdate
 from bronze.erp_cust_az12 
 where bdate < '1926-01-01' or bdate > getdate()

 -- checking for cardinalarity and standardization 
select distinct 
gen,
case 
	when upper(trim(gen)) in ('Male','M') then 'Male'
	when upper(trim(gen)) in ('Female','F') then 'Female'
	else 'n/a'
end as gen
from bronze.erp_cust_az12

-- data normalization and checking matching key
select 
cid,
case 
	when cid like 'NAS%' then substring(cid,4,len(cid))
	else cid 
end as cid,
bdate,
gen 
from silver.erp_cust_az12
where case 
	when cid like 'NAS%' then substring(cid,4,len(cid))
	else cid 
end not in (select distinct cst_key from silver.crm_cust_info)

 -- identify out-of-range dates 
 select distinct 
 bdate
 from silver.erp_cust_az12 
 where bdate < '1926-01-01' or bdate > getdate()

 -- checking for cardinalarity and standardization 
select distinct 
gen
from silver.erp_cust_az12

--============================================================
-- table erp_loc_a101 (bronze and silver both)
--============================================================

-- remove unwanted signs 
select 
replace(cid,'-','') cid,
cntry 
from bronze.erp_loc_a101 
where replace(cid,'-','') not in 
(select cst_key from silver.crm_cust_info)

-- data standardization and consistency 
select distinct cntry as old_cntry,
case 
	when upper(trim(cntry)) = 'DE' then 'Germany'
	when upper(trim(cntry)) in ('US','USA') then 'United States'
	when trim(cntry) = '' or cntry is null then 'n/a'
	else trim(cntry) 
end as cntry
from bronze.erp_loc_a101 

-- remove unwanted signs 
select 
replace(cid,'-','') cid,
cntry 
from silver.erp_loc_a101 
where replace(cid,'-','') not in 
(select cst_key from silver.crm_cust_info)

-- data standardization and consistency 
select distinct cntry 
from silver.erp_loc_a101 

select * from silver.erp_loc_a101

--============================================================
-- table erp_px_cat_g1v2 (bronze and silver both)
--============================================================

-- checking for unwanted spaces 
select * from bronze.erp_px_cat_g1v2 
where cat <> trim(cat) or subcat <> trim(subcat) 
or maintenance <> trim(maintenance)

-- data standardization and consistency 
select distinct 
cat 
from bronze.erp_px_cat_g1v2

-- data standardization and consistency 
select distinct 
subcat 
from bronze.erp_px_cat_g1v2

-- data standardization and consistency 
select distinct 
maintenance
from bronze.erp_px_cat_g1v2

--
-- checking for unwanted spaces 
select * from silver.erp_px_cat_g1v2 
where cat <> trim(cat) or subcat <> trim(subcat) 
or maintenance <> trim(maintenance)

-- data standardization and consistency 
select distinct 
cat 
from silver.erp_px_cat_g1v2

-- data standardization and consistency 
select distinct 
subcat 
from silver.erp_px_cat_g1v2

-- data standardization and consistency 
select distinct 
maintenance
from silver.erp_px_cat_g1v2

select * from silver.erp_px_cat_g1v2
