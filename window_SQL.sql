create database window_sql;
use window_sql;

CREATE TABLE sales_data (
  sale_id INT PRIMARY KEY,
  customer_id INT,
  region VARCHAR(20),
  sales_date DATE,
  product VARCHAR(50),
  quantity INT,
  price DECIMAL(10,2),
  sales_rep VARCHAR(50)
);

INSERT INTO sales_data VALUES
(1,101,'East','2024-01-02','Laptop',1,800,'John'),
(2,102,'West','2024-01-05','Phone',2,500,'Sara'),
(3,103,'East','2024-01-05','Tablet',1,300,'John'),
(4,104,'North','2024-01-06','Phone',1,600,'Alice'),
(5,101,'East','2024-01-08','Laptop',2,800,'John'),
(6,105,'South','2024-01-10','Laptop',1,900,'Mike'),
(7,102,'West','2024-01-12','Tablet',3,350,'Sara'),
(8,103,'East','2024-01-15','Laptop',1,850,'John'),
(9,106,'North','2024-01-18','Phone',1,500,'Alice'),
(10,107,'South','2024-01-20','Laptop',1,950,'Mike');

select * from sales_data;

-- 1) Find total sales amount per sale and show running total by date.

select sales_date,
       sum(quantity * price) as daily_sales,
       sum(sum(quantity * price)) over(order by sales_date) as running_total
from sales_data
group by sales_date;   

-- 2) Rank sales reps based on total revenue (highest first).  

select sales_rep,
       sum(quantity * price) as total_revenue,
       rank() over(order by sum(quantity * price) desc) as rnk
from sales_data
group by sales_rep;

-- 3) Get row number for each sale per region ordered by sales_date.

select region, 
       sale_id,
       sales_date,
       row_number() over(partition by region order by sales_date) as region_sale_no
from sales_data;

-- 4) Find each sale’s revenue and show average revenue per region.

select region,
       sale_id,
       (quantity * price) as total_revenue,
       avg(quantity * price) over(partition by region) as avg_region_revenue
       from sales_data;
       
-- 5) Show previous sale date for each customer using LAG.

select customer_id,
       sales_date,
       lag(sales_date) over(partition by customer_id order by sales_date) as previous_sale_date
	   from sales_data;
       
-- 6) Show next sale date for each customer using LEAD.

select customer_id,
       sales_date,
       lead(sales_date) over(partition by customer_id order by sales_date) as next_sale_date
       from sales_data;
       
-- 7) Calculate days between each sale for every customer.

select customer_id,
       sales_date,
       lag(sales_date) over(partition by customer_id order by sales_date) as prev_days,
       datediff(sales_date,  lag(sales_date) over(partition by customer_id order by sales_date)) as days_between
       from sales_data;
       
-- 8) Find percentage contribution of each sale to total revenue of its region.

select region,
       sale_id,
       (quantity * price) as revenue,
       round((quantity * price) * 100.0 / sum(quantity * price) over(partition by region), 2) as percentage_contribution
       from sales_data;
  
-- 9) Get cumulative quantity sold per product ordered by date.

select product,
       sales_date,
       quantity,
       sum(quantity) over(partition by product order by sales_date) as cumulative_quantity
       from sales_data;
  
-- 10) Find the top 2 highest revenue sales per region.

with ranked as (

    select region,
           sale_id,
           (quantity * price) as revenue,
           dense_rank() over(partition by region order by (quantity * price) desc) as rnk
           from sales_data
)
select region, sale_id, revenue
from ranked
where rnk <= 2;

-- 11) Compare each rep’s revenue to the region average.

select sales_rep,
       region,
       sum(quantity * price) as revenue,
       avg(sum(quantity * price)) over(partition by region) as avg_region_revenue,
       sum(quantity * price) - avg(sum(quantity * price)) over(partition by region) as diff_from_avg
       from sales_data
       group by sales_rep, region;
       
-- 12) Calculate 3-day moving average of daily sales.

with daily_sales as (

select sales_date,
       sum(quantity * price) as total_sales
       from sales_data
       group by sales_date

)   

select sales_date,
       total_sales,
       round(avg(total_sales) over(order by sales_date rows between 2 preceding and current row), 2) as moving_avg
       from daily_sales;
       
-- 13) Get region-wise rank of reps based on their average sale price.

select region, 
       sales_rep,
       avg(price) as avg_price,
       dense_rank() over(partition by region order by avg(price) desc) as rnk
from sales_data
group by region, sales_rep;  

-- 14) Find reps who consistently increase revenue (compare with previous sale).

select sales_rep,
       sales_date,
       (quantity * price) as revenue,
       lag(quantity * price) over(partition by sales_rep order by sales_date) as previous_revenue,
       case when (quantity * price) > lag(quantity * price) over(partition by sales_rep order by sales_date) 
       then 'Increased' else 'Decreased' end as trend
from sales_data;
  
-- 15) Find the first and last sale date per customer.
    
select distinct customer_id,
       FIRST_VALUE(sales_date) OVER (PARTITION BY customer_id ORDER BY sales_date) AS first_purchase,
  LAST_VALUE(sales_date) OVER (PARTITION BY customer_id ORDER BY sales_date RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_purchase
from sales_data;     
    
    
;
select * from sales_data;       
