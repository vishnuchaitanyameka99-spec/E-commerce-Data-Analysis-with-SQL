-- Import the dataset and do usual exploratory analysis steps like checking the
-- structure & characteristics of the dataset:
-- Data type of all columns in the "customers" table.
select * from `SQLDATASET.customers` limit 10;
-- Get the time range between which the orders were placed.
select * from `SQLDATASET.orders`;
SELECT min(order_purchase_timestamp) as start_time,max(order_purchase_timestamp) as end_time from 
SQLDATASET.orders;
-- Count the Cities & States of customers who ordered during the given period.
select count(c.customer_city) as City_Count,c.customer_state
from `SQLDATASET.customers` as c 
join `SQLDATASET.orders` as o 
on c.customer_id = o.customer_id
where extract(YEAR from o.order_purchase_timestamp) = 2018 and 
extract(MONTH from o.order_purchase_timestamp) between 1 and 5
group by c.customer_state;

-- Is there a growing trend in the no. of orders placed over the past years?
select extract(MONTH from order_purchase_timestamp) as month,
count(order_id) as order_num 
from `SQLDATASET.orders`
group by extract(month from order_purchase_timestamp)
order by order_num desc;

-- During what time of the day, do the Brazilian customers mostly place
-- their orders? (Dawn, Morning, Afternoon or Night)
-- ■ 0-6 hrs : Dawn
-- ■ 7-12 hrs : Mornings
-- ■ 13-18 hrs : Afternoon
-- ■ 19-23 hrs : Night
select extract(hour from order_purchase_timestamp) as Order_Time,
count(order_id) as order_num
from `SQLDATASET.orders`
group by extract(hour from order_purchase_timestamp)
order by order_num desc;

-- Get the month on month no. of orders placed in each state

select 
extract(month from order_purchase_timestamp) as month,
extract(year from order_purchase_timestamp) as year,
count(*) as order_num
from `SQLDATASET.orders`
group by year,month
order by year,month;

-- How are the customers distributed across all the states of brazil?
select customer_city,customer_state,count(distinct(customer_id)) as customer_count
from `SQLDATASET.customers`
group by customer_city,customer_state
order by customer_count desc;

-- Get the % increase in the cost of orders from year 2017 to 2018
-- (include months between Jan to Aug only).
-- You can use the "pay
--step-1- calculate total payments per year;
WITH yearly_totals AS (
    SELECT 
        EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
        SUM(p.payment_value) AS total_payment
    FROM `SQLDATASET.payments` AS p
    JOIN `SQLDATASET.orders` AS o
        ON p.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_purchase_timestamp) IN (2017, 2018)
      AND EXTRACT(MONTH FROM o.order_purchase_timestamp) BETWEEN 1 AND 8
    GROUP BY EXTRACT(YEAR FROM o.order_purchase_timestamp)
)
--step -2 Use LEAD window function to compare each year's payments with the previous year
, yearly_comparisons AS (
    SELECT 
        year,
        total_payment,
        LEAD(total_payment) OVER (ORDER BY year DESC) AS prev_year_payment
    FROM yearly_totals
)
--step -3 calculate % increase
SELECT 
    ROUND(((total_payment - prev_year_payment) / prev_year_payment) * 100, 2) AS pct_increase
FROM yearly_comparisons;

--Calculate the Total & Average value of order price for each state.
--Calculate the Total & Average value of order freight for each state.

select 
c.customer_state,
round(avg(price),2) as avg_price,
sum(price) as sum_price,
avg(freight_value) as avg_freight_value,
sum(freight_value) as sum_freight_value
from `SQLDATASET.orders` as o 
join `SQLDATASET.order_items` as oi 
on o.order_id = oi.order_id 
join `SQLDATASET.customers` as c 
on o.customer_id = c.customer_id
group by c.customer_state;

-- Find the no. of days taken to deliver each order from the order’s
-- purchase date as delivery time.
-- Also, calculate the difference (in days) between the estimated & actual
-- delivery date of an order.
-- Do this in a single query.
-- You can calculate the delivery time and the difference between the
-- estimated & actual delivery date using the given formula:
-- ■ time_to_deliver = order_delivered_customer_date -
-- order_purchase_timestamp
-- ■ diff_estimated_delivery = order_delivered_customer_date -
-- order_estimated_delivery_date

select order_id,
date_diff(date(order_delivered_customer_date),date(order_purchase_timestamp),day) as Time_to_deliver,
date_diff(date(order_delivered_customer_date),date(order_estimated_delivery_date),day) as Diff_Estimated_Delivery
from `SQLDATASET.orders`;

-- Find out the top 5 states with the highest & lowest average freightcvalue.
select 
c.customer_state,
avg(freight_value) as avg_freight_value
from `SQLDATASET.orders` as o
join `SQLDATASET.order_items` as oi 
on o.order_id=oi.order_id 
join `SQLDATASET.customers` as c
on o.customer_id=c.customer_id
group by customer_state 
order by avg_freight_value desc 
limit 5;

select 
c.customer_state,
avg(freight_value) as avg_freight_value
from `SQLDATASET.orders` as o
join `SQLDATASET.order_items` as oi 
on o.order_id=oi.order_id 
join `SQLDATASET.customers` as c
on o.customer_id=c.customer_id
group by customer_state 
order by avg_freight_value asc 
limit 5;

-- Find out the top 5 states with the highest & lowest average delivery time.
select 
c.customer_state,
avg(extract(date from o.order_delivered_customer_date)-extract(date from o.order_purchase_timestamp)) as avg_time_delivery
from `SQLDATASET.orders` as o
join `SQLDATASET.order_items` as oi 
on o.order_id=oi.order_id 
join `SQLDATASET.customers` as c
on o.customer_id=c.customer_id
group by customer_state 
order by avg_time_delivery asc
limit 5;


-- Find the month on month no. of orders placed using different payment types.
select 
p.payment_type,
extract(year from order_purchase_timestamp) as Year,
extract(Month from order_purchase_timestamp) as Month,
count(distinct o.order_id) as order_count
from `SQLDATASET.orders` as o 
inner join `SQLDATASET.payments` as p     
on o.order_id = p.order_id
group by  payment_type,year,month
order by payment_type,year,month;

-- Find the no. of orders placed on the basis of the payment installments that have been paid

select 
payment_installments,
count(distinct(order_id)) as orders_count
from `SQLDATASET.payments`
group by payment_installments;