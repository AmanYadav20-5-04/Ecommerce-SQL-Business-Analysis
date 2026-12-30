use ecommerce_portfolio;

-- Check duplicate customer IDs 
select customer_id, count(*) as total_records
from customers
group by customer_id
having count(*)>1;


#missing category name in products
select count(*) as prod_null_in_name
from products
where product_category_name is null;
-- 610

#Count orders with missing customer delivery dates
select count(*) as miss_delivery_date
from orders
where order_delivered_customer_date is null ;
-- 2965

#Check if delivered orders have missing delivery dates
select count(*) as miss_delivery_date
from orders
where order_delivered_customer_date is null and order_status = 'delivered';


#Find order items with zero or negative prices
select order_item_id,order_id,product_id
from order_items
where price<=0;
-- 0
#Find payments with negative payment values
select order_id 
from payments
where payment_value <0 ;
-- 0 negative payments; 9 zero-value payment records were identified separately.

#Find orders whose customer ID does not exist in the customers table
select order_id
from orders o
left join customers c
	on o.customer_id=c.customer_id
where c.customer_id is  null;
-- 0

-- SELECT o.order_id, o.customer_id
-- FROM orders o
-- WHERE NOT EXISTS (
--     SELECT 1
--     FROM customers c
--     WHERE c.customer_id = o.customer_id
-- );


#missing delivered dates status-wise
select order_status, count(*) as total_missing_dates
from orders
where order_delivered_customer_date is null
group by order_status
order by count(*) desc;

#order_status and payment type for zero or negative payment_records
select o.order_id,o.order_status,p.payment_type,p.payment_value
from orders o
left join payments p 
	on o.order_id =p.order_id
where p.payment_value<=0
order by o.order_status,p.payment_type;

#percentage of missing products category
select  round(avg(if (product_category_name is null,1,0))*100,2) as missing_percentage
from products;


select product_category_name, count(*)
from category_translation
group by product_category_name
having count(*) > 1;
# 0  means every product category name is unique 

-- The translation header BOM is handled during import in 01_database_setup.sql.
show columns from category_translation;

create or replace view v_product_clean as 
select
	p.product_id,
	coalesce(
		t.product_category_name_english,
		p.product_category_name,
		'Unknown'
	) as product_category,

	p.product_name_lenght as product_name_length,
	p.product_description_lenght as product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
    

from products p
left join category_translation t
	on p.product_category_name=t.product_category_name;

select * from v_product_clean limit 10;

select count(*) from v_product_clean;
-- 32951

select count(*) 
from v_product_clean
where product_category = 'Unknown';
-- 610
