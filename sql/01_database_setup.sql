-- run once in a fresh schema using mysql 8.0; see the readme for the csv import directory.
create database ecommerce_portfolio character set utf8mb4 collate utf8mb4_0900_ai_ci;

use ecommerce_portfolio;

-- The original translation file has a BOM in its header; skipping the header avoids it.
create table category_translation (
    product_category_name varchar(100) primary key,
    product_category_name_english varchar(100)
);

load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
into table category_translation
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) from category_translation;

show variables like 'local_infile';

show variables like 'secure_file_priv';


create table customers(
	customer_id char(32) primary key,
    customer_unique_id char(32),
    customer_zip_code_prefix varchar(5),
    customer_city varchar(100),
    customer_state char(2)
);

load data infile 
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'

into table customers
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows;


select count(*) from customers;


create table orders(
	order_id char(32) primary key,
    customer_id char(32),
    order_status varchar(30),
    order_purchase_timestamp datetime,
    order_approved_at datetime,
    order_delivered_carrier_date datetime,
    order_delivered_customer_date datetime,
    order_estimated_delivery_date datetime
);
load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
into table orders
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows

(order_id,
 customer_id,
 order_status,
 @purchase_date,
 @approved_date,
 @carrier_date,
 @delivery_date,
 @estimated_date)

set
order_purchase_timestamp = nullif(@purchase_date, ''),
order_approved_at = nullif(@approved_date, ''),
order_delivered_carrier_date = nullif(@carrier_date, ''),
order_delivered_customer_date = nullif(@delivery_date, ''),
order_estimated_delivery_date = nullif(@estimated_date, '');

select count(*) from orders;

select * from orders limit 10;


create table order_items (
    order_id char(32),
    order_item_id int,
    product_id char(32),
    seller_id char(32),
    shipping_limit_date datetime,
    price decimal(10,2),
    freight_value decimal(10,2),

    primary key (order_id, order_item_id)
);
load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
into table order_items
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) from order_items;

select * from order_items limit 10;

create table products (
    product_id char(32) primary key,
    product_category_name varchar(100),
    product_name_lenght int,
    product_description_lenght int,
    product_photos_qty int,
    product_weight_g int,
    product_length_cm int,
    product_height_cm int,
    product_width_cm int
);

load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
into table products
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows

(product_id, @category, @name_length,
 @description_length, @photos, @weight,
 @length, @height, @width)

set
product_category_name = nullif(@category, ''),
product_name_lenght = nullif(@name_length, ''),
product_description_lenght = nullif(@description_length, ''),
product_photos_qty = nullif(@photos, ''),
product_weight_g = nullif(@weight, ''),
product_length_cm = nullif(@length, ''),
product_height_cm = nullif(@height, ''),
product_width_cm = nullif(@width, '');

select count(*) from products;

create table payments (
    order_id char(32),
    payment_sequential int,
    payment_type varchar(30),
    payment_installments int,
    payment_value decimal(10,2),

    primary key (order_id, payment_sequential)
);

load data infile
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
into table payments
character set utf8mb4
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows;

select count(*) from payments;
