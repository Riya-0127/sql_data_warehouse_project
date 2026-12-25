-- transformation & insertion -------- crm_cust_info --------
insert into silver.crm_cust_info(
	cst_id,
	cst_key,
	cst_firstname,
	cst_lastname,
	cst_marital_status,
	cst_gndr,
	cst_create_date
)
select 
	t.cst_id,
	t.cst_key,
	TRIM(t.cst_firstname),
	trim(t.cst_lastname),
	case when UPPER(trim(t.cst_marital_status )) = 'S' then 'Single' 
		 when UPPER(trim(t.cst_marital_status)) = 'M' then 'Married'
		 else 'Unknown'
	end cst_marital_status,
	case when UPPER(trim(cst_gndr)) = 'F' then 'Female' 
		 when UPPER(trim(cst_gndr)) = 'M' then 'Male'
		 else 'Unknown'
	end cst_gndr,
	t.cst_create_date
from (
	select *, row_number() over (partition by cst_id order by cst_create_date desc) as flag_last
	from bronze.crm_cust_info
	where cst_id is not null 
) t where t.flag_last = 1;

select * from silver.crm_cust_info;



-- transformation & insertion -------- crm_prd_info --------

insert into silver.crm_prd_info(
	prd_id,
	cat_id,
	prd_key,
	prd_nm,
	prd_cost,
	prd_line,
	prd_start_dt,
	prd_end_dt
)
select prd_id,
replace(substring(prd_key, 1, 5), '-', '_') as cat_id,
substring(prd_key, 7, length(prd_key)) as prd_key,
prd_nm,
coalesce(prd_cost, 0) as prd_cost,
case upper(trim(prd_line))
	when 'M' then 'Mountain' 
	when 'R' then 'Road'
	when 'S' then 'Other Sales'
	when 'T' then 'Tourism'
	else 'Unknown'
end as prd_line,
cast(prd_start_dt as date) as prd_start_dt,
cast(
	lead(prd_start_dt) over (
		partition by prd_key 
		order by prd_start_dt
		) as date 
	)- 1 as prd_end_dt
from bronze.crm_prd_info;



-- transformation & insertion -------- crm_sales_details --------

insert into silver.crm_sales_details(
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
select sls_ord_num,
sls_prd_key,
sls_cust_id,
case when sls_order_dt = 0 or length(sls_order_dt::TEXT) != 8 then null 
	else cast(cast(sls_order_dt as varchar) as date)
end as sls_order_dt,
case when sls_ship_dt = 0 or length(sls_ship_dt::TEXT) != 8 then null 
	else cast(cast(sls_ship_dt as varchar) as date)
end as sls_ship_dt,
case when sls_due_dt = 0 or length(sls_due_dt::TEXT) != 8 then null 
	else cast(cast(sls_due_dt as varchar) as date)
end as sls_due_dt,
case when sls_sales is null or sls_sales <= 0 or sls_sales != sls_quantity * abs(sls_price)
		then sls_quantity * abs(sls_price)
	else sls_sales
end as sls_sales,
sls_quantity,
case when sls_price is null or sls_price <= 0
		then sls_sales / coalesce(sls_quantity, 0)
	else sls_price
end as sls_price
from bronze.crm_sales_details;







-- transformation & insertion -------- erp_cust_az12 --------

insert into silver.erp_cust_az12 (cid, bdate, gen)
select 
case when cid like 'NAS%' then substring(cid, '4', length(cid)) end as cid,
case when bdate > now() then null else bdate end as bdate,
case when upper(trim(gen)) in ('F', 'FEMALE') then 'Female'
	 when upper(trim(gen)) in ('M', 'MALE') then 'Male'
	 else 'Unknown'
end as gen
from bronze.erp_cust_az12;

-- transformation & insertion -------- erp_loc_a101 --------
insert into silver.erp_loc_a101(
	cid,
	cntry
)
select replace(cid, '-', '') as cid,
case when trim(cntry) = 'DE' then 'Germany'
	when trim(cntry) in ('US', 'USA') then 'United States'
	when trim(cntry) = '' or cntry is null then 'Unknown'
	else trim(cntry)
end as cntry
from bronze.erp_loc_a101;




insert into silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
select id, cat, subcat, maintenance 
from bronze.erp_px_cat_g1v2 epcgv;




