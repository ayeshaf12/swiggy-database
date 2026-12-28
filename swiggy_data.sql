SELECT * FROM swiggy_data;

--- Renaming the column name to snake case 
EXEC sp_rename 'swiggy_data.State', 'state', 'COLUMN';
EXEC sp_rename 'swiggy_data.City', 'city', 'COLUMN';
EXEC sp_rename 'swiggy_data.Order_Date', 'order_date', 'COLUMN';
EXEC sp_rename 'swiggy_data.Restaurant_Name', 'restaurant_name', 'COLUMN';
EXEC sp_rename 'swiggy_data.Location', 'location', 'COLUMN';
EXEC sp_rename 'swiggy_data.Category', 'category', 'COLUMN';
EXEC sp_rename 'swiggy_data.Dish_Name', 'dish_name', 'COLUMN';
EXEC sp_rename 'swiggy_data.Price_INR', 'price_inr', 'COLUMN';
EXEC sp_rename 'swiggy_data.Rating', 'rating', 'COLUMN';
EXEC sp_rename 'swiggy_data.Rating_Count', 'rating_count', 'COLUMN';



--Data Validation & cleaning
--Null checks - here  count cant also be used , not distinct count
SELECT
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_state,
	SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
	SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
	SUM(CASE WHEN restaurant_name IS NULL THEN 1 ELSE 0 END) AS null_restaurant,
	SUM(CASE WHEN location IS NULL THEN 1 ELSE 0 END) AS null_location,
	SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS null_category,
	SUM(CASE WHEN dish_name IS NULL THEN 1 ELSE 0 END) AS null_dish,
	SUM(CASE WHEN price_inr IS NULL THEN 1 ELSE 0 END) AS null_price,
	SUM(CASE WHEN rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
	SUM(CASE WHEN rating_count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;

---Removing blank or empty strings - we will do it for dimensional values only 
SELECT * FROM Swiggy_Data
where state='' or city='' or order_date='' or restaurant_name='' or location='' or category='' or dish_name='' ;


--Detect duplicate
--whenever you are using any agregation like sum , count you have to use group by
select
state, city, order_date,restaurant_name,location,category, dish_name,price_inr,rating,rating_count,count(*) as cnt
from swiggy_data 
group by
state, city, order_date,restaurant_name,location,category, dish_name,price_inr,rating,rating_count
having count(*) > 1;

---Delete the duplicates
WITH CTE AS (
SELECT *, ROW_NUMBER() over(
	partition by state, city, order_date,restaurant_name,location,category, dish_name,price_inr,rating,rating_count
order by(select null)
) as rn
from swiggy_data
)
delete from CTE where rn>1;


---Creating schema
---Dimesion tables
---Date table
create table dim_date(
	date_id INT IDENTITY(1,1) primary key,
	full_date date,
	year int,
	month int,
	month_name varchar(20),
	quarter int,
	day int, 
	week int
)
select * from dim_date;

---dim location
create table dim_location(
	location_id int identity(1,1) primary key,
	state varchar(100),
	city varchar(100),
	location varchar(200)
);
select * from dim_location;

---dim restaurant
create table dim_restaurant(
	restaurant_id int identity(1,1) primary key, 
	restaurant_name varchar(200)
);
select * from dim_restaurant;

---dim_category
create table dim_category(
	category_id int identity(1,1) primary key,
	category varchar(200)
);
select * from dim_category;

---dim_dish
create table dim_dish(
	dish_id int identity(1,1) primary key,
	dish_name varchar(200)
);
select * from dim_dish;

select * from swiggy_data;

-- create fact table
create table fact_swiggy_orders(
	order_id int identity(1,1) primary key,

	date_id int,
	price_inr decimal(10,2),
	rating decimal(4,2),
	rating_count int,

	location_id int,
	restaurant_id int,
	category_id int,
	dish_id int,

	foreign key(date_id) references dim_date(date_id),
	foreign  key(location_id) references dim_location(location_id),
	foreign key(restaurant_id) references dim_restaurant(restaurant_id),
	foreign key(category_id) references dim_category(category_id),
	foreign key(dish_id) references dim_dish(dish_id)
);
select * from fact_swiggy_orders;


----insert data in tables
--dim_date
insert into dim_date (full_date,year,month,month_name, quarter,day,week)
select distinct
	order_date,
	year(order_date),
	month(order_date),
	datename(month,order_date),
	datepart(quarter, order_date),
	day(order_date),
	datepart(week,order_date)
from swiggy_data
where order_date is not  null;


---dim_location
insert into dim_location(state,city,location)
select distinct
	state,
	city,
	location
from swiggy_data;

--dim_restaurant
insert into dim_restaurant(restaurant_name)
select distinct
	restaurant_name
from swiggy_data;

--dim_category
insert into dim_category (category)
select distinct
	category
from swiggy_data;

--dim_dish
insert into dim_dish (dish_name)
select distinct
	dish_name
from swiggy_data; 

--add data in fact table
insert into fact_swiggy_orders(date_id,price_inr,rating,rating_count,location_id,restaurant_id,category_id,dish_id)
select
	dd.date_id,
	s.price_inr,
	s.rating,
	s.rating_count,

	dl.location_id,
	dr.restaurant_id,
	dc.category_id,
	dsh.dish_id
from swiggy_data s

join dim_date dd
	on dd.full_date=s.order_date

join dim_location dl
	on dl.state=s.state
	and dl.city=s.city
	and dl.location=s.location

join dim_restaurant dr
	on dr.restaurant_name =s.restaurant_name

join dim_category dc
	on dc.category=s.category

join dim_dish dsh
	on dsh.dish_name=s.dish_name;

select * from fact_swiggy_orders f 
join dim_date d on f.date_id=d.date_id
join dim_location l on f.location_id=l.location_id
join dim_restaurant r on f.restaurant_id=r.restaurant_id
join dim_category c on f.category_id=c.category_id
join dim_dish di on f.dish_id=di.dish_id;

---KPI's
--•	Total Orders
select * from fact_swiggy_orders;

select count(*) as total_orders from fact_swiggy_orders;


--•	Total Revenue (INR Million)
select format(sum(convert(float,price_inr))/1000000,'n2') + ' INR Million'
as total_revenue from fact_swiggy_orders;

--•	Average Dish Price
select format(avg(convert(float,price_inr)),'n2') + ' INR'
as total_revenue from fact_swiggy_orders;

--•	Average Rating
select avg(rating) as avg_rating from fact_swiggy_orders;



---Granular requirements
--•	Monthly order trends
--whenenever using an aggregate function , use group by
select d.year ,d.month,d.month_name , count(*) as total_orders from fact_swiggy_orders f
join dim_date d on f.date_id=d.date_id
group by d.year ,d.month,d.month_name 
order by count(*) desc;

--•	Quarterly order trends
select d.year ,d.quarter , count(*) as total_orders from fact_swiggy_orders f
join dim_date d on f.date_id=d.date_id
group by d.year ,d.quarter order by count(*) desc ;

--•	Year-wise growth/trend
select d.year ,count(*) as total_orders from fact_swiggy_orders f
join dim_date d on f.date_id=d.date_id
group by d.year order by count(*) desc ;

--•	Day-of-week patterns
select 
	datename(weekday,d.full_date) as day_name,
	count(*) as total_orders
from fact_swiggy_orders f
join dim_date d on f.date_id=d.date_id
group by datename(weekday, d.full_date),datepart(weekday,d.full_date)
order by datepart(weekday,d.full_date);


--•	Top 10 cities by order volume
--using group by here since using aggregation here
-- to find out bottom 10, dont write bottom ,just write asc
select top 10
l.city,
count(*) as total_orders from fact_swiggy_orders f
join dim_location l
on l.location_id=f.location_id
group by l.city
order by count(*) desc;

-- Total Revenue by City (Highest to Lowest)
select top 10
l.city,
sum(f.price_INR) as total_revenue from fact_swiggy_orders f
join dim_location l
on l.location_id =f.location_id
group by l.city
order by sum(f.price_inr) desc;

--•	Revenue contribution by states
select top 10
l.state,
sum(f.price_INR) as total_revenue from fact_swiggy_orders f
join dim_location l
on l.location_id =f.location_id
group by l.state
order by sum(f.price_inr) desc;

--•	Top 10 restaurants by orders
select top 10
r.restaurant_name,
sum(f.price_INR) as total_revenue from fact_swiggy_orders f
join dim_restaurant r
on r.restaurant_id = f.restaurant_id
group by r.restaurant_name
order by sum(f.price_inr) desc;

--•	Top categories (Indian, Chinese, etc.)
select
	c.category,
	count(*) as total_orders
from fact_swiggy_orders f
join dim_category c on f.category_id = c.category_id
group by c.category
order by total_orders desc; 

--•	Most ordered dishes
select top 10
	d.dish_name,
	count(*) as order_count
from fact_swiggy_orders f
join dim_dish d on f.dish_id= d.dish_id
group by d.dish_name
order by order_count desc;

--•	Cuisine performance → Orders + Avg Rating
select top 10
	c.category,
	count(*) as total_orders,
	avg(convert(float,f.rating)) as avg_rating
from fact_swiggy_orders f
join dim_category c on f.category_id=c.category_id
group by c.category
order by total_orders desc;

--Total orders by price  range
SELECT
	CASE
		WHEN CONVERT(FLOAT, price_inr) < 100 THEN 'Under 100'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 100 AND 199 THEN '100-199'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 200 AND 299 THEN '200-299'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 300 AND 499 THEN '300-499'
		ELSE '500+'
	END AS price_range,
	COUNT(*) AS total_orders
FROM fact_swiggy_orders
GROUP BY 
	CASE
		WHEN CONVERT(FLOAT, price_inr) < 100 THEN 'Under 100'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 100 AND 199 THEN '100-199'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 200 AND 299 THEN '200-299'
		WHEN CONVERT(FLOAT, price_inr) BETWEEN 300 AND 499 THEN '300-499'
		ELSE '500+'
	END
ORDER BY total_orders DESC;


--Distribution of dish ratings from 1–5.
select 
	rating,
	count(*) as rating_count
from fact_swiggy_orders
group by rating
order by count(*) desc;

SELECT COUNT(*) AS raw_count FROM swiggy_data;    
SELECT COUNT(*) AS fact_count FROM fact_swiggy_orders;