use ecommerce_portfolio;

# Gross Merchandise value(GMV) ---> sum of item prices for delivered orders,excluding freight
# Total orders 				   ---> All Distinct orders
# Successfull orders           ---> Orders with status delivered
# Unique customers             ---> Distinct customer_unique_id
# Average Order Value          ---> Delivered GMV ÷ distinct delivered orders represented in order items
# Cancellation rate			   ---> Cancelled orders ÷ total orders × 100
# Currency 					   ---> Brazilian Real (BRL)

#Level 1 — Business Overview & KPIs

#Q1
select sum(i.price) as total_gmv
from orders o
left join order_items i
	on o.order_id=i.order_id
where o.order_status='delivered';
-- 13221498.11

#Q2
select count(distinct c.customer_unique_id) as unique_customers,
	count(distinct o.order_id) as total_delivered_orders
from orders o
left join customers c
	on o.customer_id=c.customer_id
where o.order_status='delivered';
-- 93358	96478

#Q3
select  round(sum(i.price)/count(distinct i.order_id),2) as average_order_value
from order_items i
left join orders o
	on i.order_id=o.order_id
where order_status='delivered';
-- 137.04 BRL; use as a baseline for testing basket-building initiatives.

#Q4
select round(avg(case when order_status='canceled' then 1 else 0 end)*100,2) as cancellation_rate
from orders;
-- 0.63% of all orders were canceled.  

#Q5
select payment_type, count(*) as payment_used
from payments
group by payment_type
order by count(*) desc;

#Level 2: Business Performance Analysis

-- Q6: Calculate monthly GMV and delivered order count.

select
    date_format(o.order_purchase_timestamp, '%Y-%m') as sales_month,
    round(sum(i.price), 2) as gmv,
    count(distinct o.order_id) as total_orders
from orders o
left join order_items i
    on o.order_id = i.order_id
where o.order_status = 'delivered'
group by sales_month
order by sales_month;


-- Q7: Find the top 10 product categories by delivered GMV.

select
    coalesce(p.product_category, 'Unknown') as product_category,
    round(sum(i.price), 2) as gmv
from orders o
join order_items i
    on o.order_id = i.order_id
left join v_product_clean p
    on i.product_id = p.product_id
where o.order_status = 'delivered'
group by coalesce(p.product_category, 'Unknown')
order by gmv desc
limit 10;


-- Q8: Find the top 5 products by delivered units sold.

select
    i.product_id,
    p.product_category,
    count(*) as total_units_sold
from order_items i
join orders o
    on i.order_id = o.order_id
left join v_product_clean p
    on i.product_id = p.product_id
where o.order_status = 'delivered'
group by i.product_id, p.product_category
order by total_units_sold desc, i.product_id
limit 5;


-- Q9: Find the top 10 customers by total delivered
-- merchandise purchase value.

select
    c.customer_unique_id,
    round(sum(i.price), 2) as total_purchase_value
from orders o
join order_items i
    on o.order_id = i.order_id
join customers c
    on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_purchase_value desc
limit 10;


-- Q10: Calculate state-wise delivered orders and GMV.

select
    c.customer_state,
    count(distinct o.order_id) as total_orders,
    round(coalesce(sum(i.price), 0), 2) as gmv
from orders o
left join order_items i
    on o.order_id = i.order_id
join customers c
    on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_state
order by gmv desc;


-- Q11: Calculate the percentage of customers who placed
-- more than one delivered order.

with customer_orders as (
    select
        c.customer_unique_id,
        count(distinct o.order_id) as total_orders
    from orders o
    join customers c
        on o.customer_id = c.customer_id
    where o.order_status = 'delivered'
    group by c.customer_unique_id
)

select
    count(*) as total_customers,
    
    sum(case when total_orders > 1 then 1 else 0 end)
        as repeat_customers,
        
    round(
        sum(case when total_orders > 1 then 1 else 0 end)
        * 100.0 / count(*), 2
    ) as repeat_customer_percentage
from customer_orders;


-- Q12: Calculate average delivery time in days
-- for each customer state.

select
    c.customer_state,
    round(
        avg(datediff(
            o.order_delivered_customer_date,
            o.order_purchase_timestamp
        )), 2
    ) as avg_delivery_time_in_days
from orders o
join customers c
    on o.customer_id = c.customer_id
where o.order_status = 'delivered'
    and o.order_delivered_customer_date is not null
group by c.customer_state
order by avg_delivery_time_in_days asc;


# Level 3 — Advanced Business Analysis

# Q13: Month-over-month GMV growth in 2017
with monthly_gmv as (
	select date_format(o.order_purchase_timestamp,'%Y-%m') as month,
			sum(i.price) as gmv
    from orders o
    left join order_items i
		on o.order_id=i.order_id
	where o.order_status = 'delivered'
        and o.order_purchase_timestamp >= '2017-01-01'
        and o.order_purchase_timestamp < '2018-01-01'
    group by date_format(o.order_purchase_timestamp,'%Y-%m')
    
),
previous_month as (
	select month,gmv,lag(gmv) over(order by month) as prev_gmv
    from monthly_gmv
)

select  month as sales_month,gmv,prev_gmv as previous_month_gmv, round((gmv-prev_gmv)*100/nullif(prev_gmv,0),2) as growth_percentage
from previous_month
order by month asc;

# Q14: Cumulative monthly GMV in 2017
with monthly_gmv as (
	select date_format(o.order_purchase_timestamp,'%Y-%m') as month,
			sum(i.price) as gmv
    from orders o
    left join order_items i
		on o.order_id=i.order_id
	where o.order_status = 'delivered'
        and o.order_purchase_timestamp >= '2017-01-01'
        and o.order_purchase_timestamp < '2018-01-01'
    group by date_format(o.order_purchase_timestamp,'%Y-%m')
    
),
	 cumulative_gmv as (
		select  month as sales_month ,
				gmv as monthly_gmv,
				sum(gmv) over(order by month rows between unbounded preceding and current row) as cumulative_gmv
        from monthly_gmv
	 
)

select *
from cumulative_gmv
order by sales_month asc;

#Q15 Top 3 Products in Each Category
with product_gmv as (
    select
        v.product_category,
        i.product_id,
        sum(i.price) as gmv
    from order_items i
    left join v_product_clean v
        on i.product_id = v.product_id
    left join orders o
        on i.order_id = o.order_id
    where o.order_status = 'delivered'
    group by v.product_category, i.product_id
),

ranked_products as (
    select
        product_category,
        product_id,
        gmv,
        dense_rank() over (
            partition by product_category
            order by gmv desc
        ) as rnk
    from product_gmv
)

select *
from ranked_products
where rnk <= 3
order by product_category, rnk;

#Q16 Customer Segmentation

with cust as(
		select c.customer_unique_id,sum(i.price) as total_value
        from orders o
        join order_items i
			on o.order_id=i.order_id
		join customers c
			on o.customer_id = c.customer_id
		where order_status='delivered'
		group by c.customer_unique_id
),

segmentation as (
		select customer_unique_id,total_value,
				case when total_value>=500 then 'High-value'
					when total_value>=100 then 'Medium-value'
                    else 'Low-value'
                    end as customer_segment                    
        from cust
)
select 
	customer_segment,
    count(*) as total_customers,
    round(sum(total_value),2) as total_gmv,
    round(avg(total_value),2) as average_customer_value
from segmentation
group by customer_segment
order by average_customer_value desc;


#Q17 Customer Repeat Purchase Analysis
with customer_purchases as (
    select
        c.customer_unique_id,
        o.order_purchase_timestamp,

        row_number() over (
            partition by c.customer_unique_id
            order by o.order_purchase_timestamp, o.order_id
        ) as order_rank,

        lag(o.order_purchase_timestamp) over (
            partition by c.customer_unique_id
            order by o.order_purchase_timestamp, o.order_id
        ) as previous_purchase

    from orders o
    join customers c
        on o.customer_id = c.customer_id
    where o.order_status = 'delivered'
        and o.order_purchase_timestamp is not null
)

select
    count(*) as repeat_customers,
    round(avg(datediff(
        order_purchase_timestamp,
        previous_purchase
    )), 2) as avg_days_to_second_purchase
from customer_purchases
where order_rank = 2;



#Q18 On-Time Delivery Performance
select c.customer_state,count(*) as total_valid_deliveries, 
		sum(if(date(order_delivered_customer_date)<=date(order_estimated_delivery_date),1,0)) as on_time_deliveries,
        sum(if(date(order_delivered_customer_date)>date(order_estimated_delivery_date),1,0)) as late_deliveries,
        round(
        sum(if(date(o.order_delivered_customer_date) <=
               date(o.order_estimated_delivery_date), 1, 0))
        * 100.0 / count(*), 2
    ) as on_time_percentage
from orders o
left join customers c
	on o.customer_id=c.customer_id
where o.order_status='delivered' 
	and o.order_delivered_customer_date is not null
    and o.order_estimated_delivery_date is not null

group by c.customer_state
order by on_time_percentage desc;
