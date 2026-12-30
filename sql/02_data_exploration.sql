use ecommerce_portfolio;

#Q1: Find the total number of customer records.
select count(*) from customers;  -- 99441 total number of customers record 

# Q2: How many actual unique customers are there?
select count(distinct customer_unique_id) from customers; -- 96096

#Q3: What are the different order statuses?
select distinct order_status 
from orders ;    -- 8 total

# Q4: What is the earliest and latest order purchase date?
select min(order_purchase_timestamp) as earliest_date, max(order_purchase_timestamp) as latest_date 
from orders ;
-- 2016-09-04 21:15:19	2018-10-17 17:30:18

#Q5: How many orders are there under each order status?
select order_status ,count(*) total_orders
from orders
group by order_status
order by total_orders desc;
