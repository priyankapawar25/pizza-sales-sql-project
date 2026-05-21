-- SQL MINI PROJECT

-- Task 1: Retrieve the total number of orders placed. 
use test;
select * from order_details; -- quantity
select * from orders;  
select * from pizza_types; 
select * from pizzas; -- price 

select
count(distinct order_id) as No_of_orders
from order_details;

-- Task 2: Calculate the total revenue generated from pizza sales.  

select 
sum(od.quantity*p.price) as Total_revenue
from order_details as od
join pizzas as p on p.pizza_id = od.pizza_id;
-- group by od.order_id,od.quantity,p.price ;

-- Task 3: Identify the highest-priced pizza. 
 select p.pizza_type_id,
		pt.name as Pizza_name,
		-- max(p.price) as Highest_priced_pizza 
        p.price as Price
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id = p.pizza_type_id 
order by p.price desc
-- group by p.pizza_type_id, pt.name 
limit 1;

select * from (
select p.pizza_type_id,
		pt.name as Pizza_name,
        p.price as Price,
        dense_rank() over(order by price desc) as rn 
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id = p.pizza_type_id 
) as a 
where rn = 1 ;

select p.pizza_id,
		pt.name as Pizza_name,
        p.price as Price
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id = p.pizza_type_id 
where p.price = (select max(price) from pizzas);

-- Task 4: Identify the most common pizza size ordered. 
use test;
-- Task 4: Identify the most common pizza size ordered. 
select * from pizzas;
select * from order_details; 
select * from pizza_types;

select p.size as Size,
		count(distinct p.pizza_id) as Pizza_id,
        sum(od.order_id) as Orders
from pizzas as p 
join order_details as od on od.pizza_id = p.pizza_id
group by p.size; 

-- Task 1: List the top 5 most ordered pizza types along with their quantities.  
select * from pizzas;
select * from order_details; 
select * from pizza_types;
select * from orders; 

select pt.pizza_type_id as Pizza_type,
      pt.name as Pizza_name,
      sum(od.quantity) as Quantity
from pizzas as p
join order_details as od on od.pizza_id = p.pizza_id
join pizza_types as pt on p.pizza_type_id = pt.pizza_type_id 
group by pt.pizza_type_id, pt.name
order by Quantity desc
limit 5; 

-- Task 2: Determine the distribution of orders by hour of the day.
select *,
	sum(hr_orders_id) over() as total_orders,
    hr_orders_id* 1.00 / sum(hr_orders_id) over() as Contribution
from 
(
select hour(time) as hr, count(distinct order_id) as hr_orders_id 
from orders
group by hour(time)
) as a 
;

-- Task 3: Determine the top 3 most ordered pizza types based on revenue. 
select * from pizzas; -- pizza id, pizza type id , size, price
select * from order_details; -- order details id, order id, pizza id,quantity
select * from pizza_types; -- pizza type id, name, category, ingredients
select * from orders; -- order id, date, time

select p.pizza_type_id as Pizza_type_id,
		pt.name as Pizza_name,
		p.price as Price,
        od.quantity as Quantity,
        od.order_id as Orders,
        (p.price * quantity) as Revenue
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
left join order_details as od on od.pizza_id=p.pizza_id
order by od.order_id desc
limit 3;

select pt.name as Pizza_name,
        sum(od.quantity * p.price ) as Revenue
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
left join order_details as od on od.pizza_id=p.pizza_id
group by pt.name 
order by Revenue desc
limit 3;

-- Task 1: Calculate the percentage contribution of each pizza type to total revenue. 

with total_per_rev as (
select pt.name as Pizza_name,
        sum(od.quantity * p.price ) as Revenue
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
left join order_details as od on od.pizza_id=p.pizza_id
group by pt.name
) 
select *,
    round(Revenue *100/sum(Revenue) over(),2) as Percentage_rev
from total_per_rev;

-- Task 2: Analyze the cumulative revenue generated over time. 
select * from pizzas; -- pizza id, pizza type id , size, price
select * from order_details; -- order details id, order id, pizza id,quantity
select * from pizza_types; -- pizza type id, name, category, ingredients
select * from orders; -- order id, date, time

with final as (
select o.date as Date,
        round(sum(od.quantity * p.price),2) as Revenue
from pizzas as p
-- left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
inner join order_details as od on od.pizza_id=p.pizza_id
left join orders as o on o.order_id = od.order_id
group by o.date
) 
select *,
 round(sum(Revenue) over(order by date rows between unbounded preceding and current row),2) as Cum_tol
 from final;

-- order by Revenue desc;
-- limit 3;

-- Task 3: Determine the top 3 most ordered pizza types based on revenue for each pizza category. 
select * from 
(
select *,
 dense_rank() over(partition by category order by Revenue) as rn
from
(
select pt.name as Pizza_name,
        pt.category as Category,
        sum(od.quantity * p.price ) as Revenue
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
left join order_details as od on od.pizza_id=p.pizza_id
group by pt.name, pt.category
) as a
) as b 
where rn <=3;
-- order by Revenue desc
-- limit 3; 

-- Task 1: Join the necessary tables to find the total quantity of each pizza category ordered. 
select * from pizzas; -- pizza id, pizza type id , size, price
select * from order_details; -- order details id, order id, pizza id,quantity
select * from pizza_types; -- pizza type id, name, category, ingredients
select * from orders; -- order id, date, time 
use test;

select pt.category as Pizza_Category,
        sum(od.quantity)  as Quantity
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id=p.pizza_type_id
left join order_details as od on od.pizza_id=p.pizza_id
group by pt.category; 


-- Task 2: Join relevant tables to find the category-wise distribution of pizzas.  

with final as (
select pt.category as Category,
		sum(od.quantity) as Quantity
from pizzas as p
left join pizza_types as pt on pt.pizza_type_id = p.pizza_type_id 
left join order_details as od on od.pizza_id=p.pizza_id
group by pt.category        
) 
 select *, 
		Quantity/ sum(Quantity) over() as Contribution 
from final; 
  

-- Task 3: Group the orders by the date and calculate the average number of pizzas ordered per day. 

with avg_no as (
select date,
		sum(od.quantity) as Avg_pizza 
from order_details as od 
inner join orders as o on o.order_id =od.order_id
group by date 
) 
select avg(Avg_pizza) from avg_no;  


