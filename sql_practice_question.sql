use sql_practice_question;
create table icc_world_cup
(
Team_1 Varchar(20),
Team_2 Varchar(20),
Winner Varchar(20)
);
INSERT INTO icc_world_cup values('India','SL','India');
INSERT INTO icc_world_cup values('SL','Aus','Aus');
INSERT INTO icc_world_cup values('SA','Eng','Eng');
INSERT INTO icc_world_cup values('Eng','NZ','NZ');
INSERT INTO icc_world_cup values('Aus','India','India');

select * from icc_world_cup;

with cte as (select Team_1 as team,case when Team_1=Winner then 1 else 0 end as point from icc_world_cup 
union all 
select Team_2 as team,case when Team_2=Winner then 1 else 0 end as point from icc_world_cup)
select distinct team, count(team) as total_no_of_match,count(case when point=1 then 1 end )as no_of_match_win, 
count(team)-count(case when point=1 then 1 end ) as no_of_match_lost 
from cte group by team ;


create table customer_orders (
order_id integer,
customer_id integer,
order_date date,
order_amount integer
);

insert into customer_orders values
(1,100,cast('2022-01-01' as date),2000),
(2,200,cast('2022-01-01' as date),2500),
(3,300,cast('2022-01-01' as date),2100),
(4,100,cast('2022-01-02' as date),2000),
(5,400,cast('2022-01-02' as date),2200),
(6,500,cast('2022-01-02' as date),2700),
(7,100,cast('2022-01-03' as date),3000),
(8,400,cast('2022-01-03' as date),1000),
(9,600,cast('2022-01-03' as date),3000);

select * from customer_orders;

with first_visit_date as (select customer_id, min(order_date) as first_order_date  from customer_orders group by customer_id) 
,cte as (select co.*, fvd.first_order_date , case when co.order_date=fvd.first_order_date then 1 else 0 end as first_visit, 
case when co.order_date!=fvd.first_order_date then 1 else 0 end as second_visit
from customer_orders as co join first_visit_date as fvd on co.customer_id=fvd.customer_id) 
select order_date,sum(first_visit) as no_of_first_visit, sum(second_visit) as repeated_visit
from cte  group by order_date order by order_date asc;

 -- or
 
 with first_visit_date as (select customer_id, min(order_date) as first_order_date  from customer_orders group by customer_id) 
select co.order_date , sum(case when co.order_date=fvd.first_order_date then 1 else 0 end )as first_visit, 
sum(case when co.order_date!=fvd.first_order_date then 1 else 0 end )as second_visit
from customer_orders as co 
join first_visit_date as fvd on co.customer_id=fvd.customer_id
group by co.order_date;


create table entries ( 
name varchar(20),
address varchar(20),
email varchar(20),
floor int,
resources varchar(10));

insert into entries 
values 
('A','Bangalore','A@gmail.com',1,'CPU'),
('A','Bangalore','A1@gmail.com',1,'CPU'),
('A','Bangalore','A2@gmail.com',2,'DESKTOP')
,('B','Bangalore','B@gmail.com',2,'DESKTOP'),
('B','Bangalore','B1@gmail.com',2,'DESKTOP'),
('B','Bangalore','B2@gmail.com',1,'MONITOR');

select * from entries;

with distinct_resources as (select distinct name, resources from entries)
, agg_resources as (select name, group_concat(resources) as used_resources from distinct_resources group by name)
,total_visit as (select name, count(1) as total_visit from entries group by name)
,floor_visit as (select name, floor,count(1) as no_of_floor_visit ,rank() over(partition by name order by count(1) desc) as rn from entries group by name , floor)
select fv.name,fv.floor as most_visited_floor, tv.total_visit, ar.used_resources 
from floor_visit as fv 
join total_visit as tv on fv.name=tv.name
join agg_resources as ar on fv.name=ar.name
where rn =1;


show tables;

with product_wise_sales as (select Product_ID,sum(Sales) as product_sales from superstore_orders 
group by Product_ID
order by product_sales desc)
select * , sum(product_sales) over(order by product_sales desc) as running_sales,
(select 0.8*sum(sales) from superstore_orders) as total_80_percent_sales
from product_wise_sales
where product_sales <=(select 0.8*sum(sales) from superstore_orders);


with product_wise_sales as (select Product_ID,sum(Sales) as product_sales from superstore_orders 
group by Product_ID),
final_result as (select * , sum(product_sales) over(order by product_sales desc) as running_sales,
0.8*sum(product_sales) over() as total_80_percent_sales
from product_wise_sales) select * from final_result where running_sales<=total_80_percent_sales;



Create table friend (pid int, fid int);
insert into friend (pid , fid ) values ('1','2');
insert into friend (pid , fid ) values ('1','3');
insert into friend (pid , fid ) values ('2','1');
insert into friend (pid , fid ) values ('2','3');
insert into friend (pid , fid ) values ('3','5');
insert into friend (pid , fid ) values ('4','2');
insert into friend (pid , fid ) values ('4','3');
insert into friend (pid , fid ) values ('4','5');

create table person (PersonID int,	Name varchar(50),	Score int);
insert into person(PersonID,Name ,Score) values('1','Alice','88');
insert into person(PersonID,Name ,Score) values('2','Bob','11');
insert into person(PersonID,Name ,Score) values('3','Devis','27');
insert into person(PersonID,Name ,Score) values('4','Tara','45');
insert into person(PersonID,Name ,Score) values('5','John','63');

select * from person;
select * from friend;

with cte as (SELECT f.pid as pid, SUM(p.Score) AS total_frd_score
FROM friend AS f 
JOIN person AS p 
    ON p.PersonID = f.fid
GROUP BY f.pid
HAVING SUM(p.Score) >= 100), count_frd as (select pid,count(*) as no_of_frds from friend  group by pid)
select c.pid,c.total_frd_score , p.Name ,cf.no_of_frds
from cte as c 
inner join person as p
on c.pid=p.PersonID
inner join count_frd as cf
on c.pid=cf.pid ;


Create table  Trips (id int, client_id int, driver_id int, city_id int, status varchar(50), request_at varchar(50));
Create table Users (users_id int, banned varchar(50), role varchar(50));
Truncate table Trips;
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('1', '1', '10', '1', 'completed', '2013-10-01');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('2', '2', '11', '1', 'cancelled_by_driver', '2013-10-01');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('3', '3', '12', '6', 'completed', '2013-10-01');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('4', '4', '13', '6', 'cancelled_by_client', '2013-10-01');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('5', '1', '10', '1', 'completed', '2013-10-02');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('6', '2', '11', '6', 'completed', '2013-10-02');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('7', '3', '12', '6', 'completed', '2013-10-02');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('8', '2', '12', '12', 'completed', '2013-10-03');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('9', '3', '10', '12', 'completed', '2013-10-03');
insert into Trips (id, client_id, driver_id, city_id, status, request_at) values ('10', '4', '13', '12', 'cancelled_by_driver', '2013-10-03');
Truncate table Users;
insert into Users (users_id, banned, role) values ('1', 'No', 'client');
insert into Users (users_id, banned, role) values ('2', 'Yes', 'client');
insert into Users (users_id, banned, role) values ('3', 'No', 'client');
insert into Users (users_id, banned, role) values ('4', 'No', 'client');
insert into Users (users_id, banned, role) values ('10', 'No', 'driver');
insert into Users (users_id, banned, role) values ('11', 'No', 'driver');
insert into Users (users_id, banned, role) values ('12', 'No', 'driver');
insert into Users (users_id, banned, role) values ('13', 'No', 'driver');


select * from Trips;
select * from Users;

select count(*) from Trips as t join Users as u 
on t.client_id=u.users_id
or t.driver_id=u.users_id;

select t.request_at,count(*) as total_trip,sum(case when t.status="cancelled_by_client" then 1 else 0 end) as client_cancelled_count,
concat(round(100*sum(case when t.status="cancelled_by_client" then 1 else 0 end )/count(*),1),'%') as percent_client_cancelled,
sum(case when t.status="cancelled_by_driver" then 1 else 0 end) as driver_cancelled_count,
concat(round(100*sum(case when t.status="cancelled_by_driver" then 1 else 0 end)/count(*),1),'%') as percent_driver_cancelled 
from Trips as t 
join Users as c on t.client_id=c.users_id
join Users as d on t.driver_id=d.users_id
where c.banned='No' and d.banned='No'
group by t.request_at;



create table players
(player_id int,
group_id int);

insert into players values (15,1);
insert into players values (25,1);
insert into players values (30,1);
insert into players values (45,1);
insert into players values (10,2);
insert into players values (35,2);
insert into players values (50,2);
insert into players values (20,3);
insert into players values (40,3);

create table matches
(
match_id int,
first_player int,
second_player int,
first_score int,
second_score int);

insert into matches values (1,15,45,3,0);
insert into matches values (2,30,25,1,2);
insert into matches values (3,30,15,2,0);
insert into matches values (4,40,20,5,2);
insert into matches values (5,35,50,1,1);

select * from matches;
select * from players;

with cte as (select first_player as player_id, first_score as score from matches
union all 
select second_player as player_id , second_score as score from matches) ,
final_score as (select p.group_id as group_id,c.player_id as player_id  ,sum(c.score) as total_score from cte as c 
join players as p on c.player_id=p.player_id
group by p.group_id,c.player_id) ,final_table as (select * , rank() over(partition by group_id order by total_score desc,player_id asc ) as rn from final_score)
select * from final_table where rn =1; 



create table userss (
user_id  int,
 join_date date,
 favorite_brand varchar(50));

 create table orders(
 order_id int,
 order_date date,
 item_id int,
 buyer_id int,
 seller_id int);

 create table items
 (
 item_id int,
 item_brand varchar(50));

insert into userss values 
(1,'2019-01-01','Lenovo'),
(2,'2019-02-09','Samsung'),
(3,'2019-01-19','LG'),
(4,'2019-05-21','HP');

 insert into items values 
 (1,'Samsung'),
 (2,'Lenovo'),
 (3,'LG'),
 (4,'HP');

 insert into orders values 
 (1,'2019-08-01',4,1,2),
 (2,'2019-08-02',2,1,3),
 (3,'2019-08-03',3,2,3),
 (4,'2019-08-04',1,4,2)
 ,(5,'2019-08-04',1,3,4),
 (6,'2019-08-05',2,2,4);

select * from userss;
select * from items;
select * from orders;


with cte as (select *, 
rank() over(partition by seller_id order by order_date asc) as rn
from orders) select * from cte where rn =2;

with cte as (select *, 
rank() over(partition by seller_id order by order_date asc) as rn
from orders) , final_table as (select c.*,u.favorite_brand,i.item_brand from cte  as c  
inner join userss as u 
on c.seller_id=u.user_id
inner join items as i 
on c.item_id=i.item_id
where rn=2) 
select seller_id as id , 
case when favorite_brand=item_brand then 'yes' else 'no' end as not_favorite_items 
from final_table;


create table tasks (
date_value date,
state varchar(10)
);

insert into tasks  values 
('2019-01-01','success'),
('2019-01-02','success'),
('2019-01-03','success'),
('2019-01-04','fail'),
('2019-01-05','fail'),
('2019-01-06','success');

with cte as (select *, row_number() over(partition by state order by date_value ) as rn , 
 DATE_SUB(date_value, INTERVAL row_number() over(partition by state order by date_value asc) 
 DAY) AS group_date
from tasks) select min(date_value) as start_date , max(date_value) as end_date , state from cte group by group_date,state order by start_date asc;



create table spending 
(
user_id int,
spend_date date,
platform varchar(10),
amount int
);

insert into spending values(1,'2019-07-01','mobile',100),(1,'2019-07-01','desktop',100),(2,'2019-07-01','mobile',100)
,(2,'2019-07-02','mobile',100),(3,'2019-07-01','desktop',100),(3,'2019-07-02','desktop',100);


with cte as (select spend_date,user_id,max(platform) as platform,
sum(amount) as amount from spending group by spend_date,user_id
having count(distinct platform)=1
union all
select spend_date,user_id,'both' as platform,
sum(amount) as amount from spending group by spend_date,user_id
having count(distinct platform)=2
union all 
select spend_date,null as user_id,'both' as platform,
0 as amount from spending ) 
select spend_date,platform,sum(amount) as total_amount,count(distinct user_id) as total_users
from cte 
group by spend_date, platform
order by spend_date, platform desc;
 
-- or
select * from spending;
with A as ( select spend_date, platform, user_id, amount, count(platform) over(partition by spend_date, user_id) as c from spending ) , 
B as ( select spend_date, 
case when c > 1 then 'both' when c = 1 and platform = 'mobile' then 'mobile' when c = 1 and platform = 'desktop' then 'desktop' else platform end as new_platform, 
user_id, amount from A 
union 
select distinct spend_date, 'both' as new_platform, null as user_id, 0 as amount from A ) 
select spend_date, new_platform, sum(amount) as total_amount, 
count(distinct user_id) as no_of_users from B group by spend_date, new_platform order by spend_date, new_platform desc;


create table sales (
product_id int,
period_start date,
period_end date,
average_daily_sales int
);

-- recursive topic
with RECURSIVE cte_numbers as (select 1 as num 
union all
select num+1 from cte_numbers where num<6) select num from cte_numbers;

insert into sales values(1,'2019-01-25','2019-02-28',100),(2,'2018-12-01','2020-01-10',10),(3,'2019-12-01','2020-01-31',1);
select * from sales;
with cte as (
select * ,datediff(period_end,period_start)+1 as no_of_days from sales) 
select * ,no_of_days*average_daily_sales as total_sales from cte ;


 with cte as ( 
SELECT product_id,2018 AS year,
GREATEST(DATEDIFF(LEAST(period_end, '2018-12-31'), GREATEST(period_start, '2018-01-01')) + 1, 0) AS no_of_days,average_daily_sales,
GREATEST(DATEDIFF(LEAST(period_end, '2018-12-31'), GREATEST(period_start, '2018-01-01')) + 1, 0) * average_daily_sales AS total_sales
FROM sales
WHERE period_start <= '2018-12-31' AND period_end >= '2018-01-01'
UNION ALL
SELECT product_id,2019 AS year,
GREATEST(DATEDIFF(LEAST(period_end, '2019-12-31'), GREATEST(period_start, '2019-01-01')) + 1, 0) AS no_of_days,average_daily_sales,
GREATEST(DATEDIFF(LEAST(period_end, '2019-12-31'), GREATEST(period_start, '2019-01-01')) + 1, 0) * average_daily_sales AS total_sales
FROM sales
WHERE period_start <= '2019-12-31' AND period_end >= '2019-01-01'
UNION ALL
SELECT product_id,2020 AS year,
GREATEST(DATEDIFF(LEAST(period_end, '2020-12-31'), GREATEST(period_start, '2020-01-01')) + 1, 0) AS no_of_days,average_daily_sales,
GREATEST(DATEDIFF(LEAST(period_end, '2020-12-31'), GREATEST(period_start, '2020-01-01')) + 1, 0) * average_daily_sales AS total_sales
FROM sales
WHERE period_start <= '2020-12-31' AND period_end >= '2020-01-01'  ) select product_id, year, total_sales from cte order by product_id;


WITH RECURSIVE cte_numbers AS (
    SELECT MIN(period_start) AS date, MAX(period_end) AS max_date FROM sales
UNION ALL
SELECT DATE_ADD(date, INTERVAL 1 DAY), max_date FROM cte_numbers WHERE date < max_date
)SELECT s.product_id,year(cm.date) as year , sum(s.average_daily_sales) as total_sales FROM cte_numbers as cm
inner join sales as s
on cm.date between period_start and period_end
group by s.product_id,year(cm.date)
order by s.product_id;


create table cus_orders
(
order_id int,
customer_id int,
product_id int
);

insert into cus_orders VALUES 
(1, 1, 1),
(1, 1, 2),
(1, 1, 3),
(2, 2, 1),
(2, 2, 2),
(2, 2, 4),
(3, 1, 5);

create table products (
id int,
name varchar(10)
);
insert into products VALUES 
(1, 'A'),
(2, 'B'),
(3, 'C'),
(4, 'D'),
(5, 'E');

select * from cus_orders;
select * from products;

with cte as (select pr1.name as p1name , pr2.name as p2name, count(1) as purchase_freq 
from cus_orders as cuo1 
inner join cus_orders as cuo2 
on cuo1.order_id=cuo2.order_id 
inner join products as pr1 
on pr1.id=cuo1.product_id 
inner join products as pr2 
on pr2.id=cuo2.product_id 
where cuo1.product_id<cuo2.product_id
group by p1name, p2name) select concat(p1name," ",p2name) as names, purchase_freq from cte; 


create table persons
(
user_id integer,
name varchar(20),
join_date date
);
INSERT INTO persons
VALUES 
(1, 'Jon', CAST('2020-02-14' AS DATE)), 
(2, 'Jane', CAST('2020-02-14' AS DATE)), 
(3, 'Jill', CAST('2020-02-15' AS DATE)), 
(4, 'Josh', CAST('2020-02-15' AS DATE)), 
(5, 'Jean', CAST('2020-02-16' AS DATE)), 
(6, 'Justin', CAST('2020-02-17' AS DATE)),
(7, 'Jeremy', CAST('2020-02-18' AS DATE));


create table events
(
user_id integer,
type varchar(10),
access_date date
);

INSERT INTO events (user_id,type, access_date)
VALUES
(1, 'Pay', '2020-03-01'), 
(2, 'Music', '2020-03-02'), 
(2, 'P', '2020-03-12'),
(3, 'Music', '2020-03-15'), 
(4, 'Music', '2020-03-15'), 
(1, 'P', '2020-03-16'), 
(3, 'P', '2020-03-22');

select * from persons;
select * from events;

with cte as (select p.user_id,p.name,p.join_date,e.type,e.access_date,datediff(e.access_date,p.join_date) as no_of_days from persons as p 
left join events as e on p.user_id=e.user_id and e.type='P'
where p.user_id in (select user_id from events where type='Music')) select count(distinct user_id) as total_numbers, sum(case when no_of_days<=30 then 1 else 0 end) as sub_within_30days  
from cte ;



create table transactions(
order_id int,
cust_id int,
order_date date,
amount int
);
delete from transactions;
insert into transactions values 
(1,1,'2020-01-15',150)
,(2,1,'2020-02-10',150)
,(3,2,'2020-01-16',150)
,(4,2,'2020-02-25',150)
,(5,3,'2020-01-10',150)
,(6,3,'2020-02-20',150)
,(7,4,'2020-01-20',150)
,(8,5,'2020-02-20',150);

select * from transactions;

SELECT 
  YEAR(t1.order_date) AS year,
  MONTH(t1.order_date) AS month,
  COUNT(DISTINCT t2.cust_id) AS repeat_customers
FROM transactions AS t1
left JOIN transactions AS t2 
  ON t1.cust_id = t2.cust_id
  AND YEAR(t1.order_date) = YEAR(DATE_ADD(t2.order_date, INTERVAL 1 MONTH))
  AND MONTH(t1.order_date) = MONTH(DATE_ADD(t2.order_date, INTERVAL 1 MONTH))
GROUP BY YEAR(t1.order_date), MONTH(t1.order_date)
ORDER BY year, month;



select  MONTH(t1.order_date) AS month,
  COUNT(DISTINCT t2.cust_id) AS repeat_customers
  from transactions as t1 left join transactions as t2 on t1.cust_id=t2.cust_id and datediff(t1.order_date,t2.order_date) in (28,29,30,31)
  group by  MONTH(t1.order_date);





CREATE TABLE booking_table(
   Booking_id       VARCHAR(3) NOT NULL 
  ,Booking_date     date NOT NULL
  ,User_id          VARCHAR(2) NOT NULL
  ,Line_of_business VARCHAR(6) NOT NULL
);
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b1','2022-03-23','u1','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b2','2022-03-27','u2','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b3','2022-03-28','u1','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b4','2022-03-31','u4','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b5','2022-04-02','u1','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b6','2022-04-02','u2','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b7','2022-04-06','u5','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b8','2022-04-06','u6','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b9','2022-04-06','u2','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b10','2022-04-10','u1','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b11','2022-04-12','u4','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b12','2022-04-16','u1','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b13','2022-04-19','u2','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b14','2022-04-20','u5','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b15','2022-04-22','u6','Flight');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b16','2022-04-26','u4','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b17','2022-04-28','u2','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b18','2022-04-30','u1','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b19','2022-05-04','u4','Hotel');
INSERT INTO booking_table(Booking_id,Booking_date,User_id,Line_of_business) VALUES ('b20','2022-05-06','u1','Flight');
;
CREATE TABLE user_table(
   User_id VARCHAR(3) NOT NULL
  ,Segment VARCHAR(2) NOT NULL
);
INSERT INTO user_table(User_id,Segment) VALUES ('u1','s1');
INSERT INTO user_table(User_id,Segment) VALUES ('u2','s1');
INSERT INTO user_table(User_id,Segment) VALUES ('u3','s1');
INSERT INTO user_table(User_id,Segment) VALUES ('u4','s2');
INSERT INTO user_table(User_id,Segment) VALUES ('u5','s2');
INSERT INTO user_table(User_id,Segment) VALUES ('u6','s3');
INSERT INTO user_table(User_id,Segment) VALUES ('u7','s3');
INSERT INTO user_table(User_id,Segment) VALUES ('u8','s3');
INSERT INTO user_table(User_id,Segment) VALUES ('u9','s3');
INSERT INTO user_table(User_id,Segment) VALUES ('u10','s3');

select * from user_table;
select * from booking_table;

with cte1 as (select ut.Segment as Segment,count(distinct bt.User_id) as Total_user_book_flight_4
from booking_table as bt join user_table as ut 
on bt.User_id=ut.User_id 
where month(bt.Booking_date)=4 and bt.Line_of_business='Flight'
group by ut.segment), 
cte2 as (select Segment,count(User_id) as total_user_count from user_table group by Segment) 
select c1.Segment,c1.total_user_book_flight_4, c2.total_user_count
from cte2 as c2 join cte1 as c1 on c1.Segment=c2.Segment;


select ut.Segment,count(distinct ut.User_id) as total_user, 
count( distinct case when month(bt.Booking_date)=4 and bt.Line_of_business='Flight' then bt.User_id  end )
 as total_userss from booking_table as bt right join user_table as ut 
 on bt.User_id=ut.User_id
group by ut.Segment;


select * from booking_table;
with cte as (
select *, row_number() over(partition by User_id order by Booking_date) as rn  from booking_table) 
select * from cte where Line_of_business='Hotel' and rn=1;


with cte as (
select *, rank() over(partition by User_id order by Booking_date) as rn  from booking_table) 
select * from cte where Line_of_business='Hotel' and rn=1;

select distinct User_id from 
(select *,first_value(Line_of_business) over(partition by User_id order by Booking_date) as first_booking from booking_table) as tabless where first_booking='Hotel' ;

 
with cte as (
select User_id, min(Booking_date) as min,max(Booking_date) as max from booking_table group by User_id) select User_id, datediff(max,min) as diff_betw_dates from cte ;

select ut.Segment,count(case when Line_of_business='Flight' then bt.User_id end) as count_flight , count(case when Line_of_business='Hotel' then bt.User_id end) as count_Hotel
from booking_table as bt join user_table as ut on bt.User_id=ut.User_id
where year(Booking_date)=2022 group by ut.Segment;


create table hall_events
(
hall_id integer,
start_date date,
end_date date
);
delete from hall_events;
insert into hall_events values 
(1,'2023-01-13','2023-01-14')
,(1,'2023-01-14','2023-01-17')
,(1,'2023-01-15','2023-01-17')
,(1,'2023-01-18','2023-01-25')
,(2,'2022-12-09','2022-12-23')
,(2,'2022-12-13','2022-12-17')
,(3,'2022-12-01','2023-01-30');

select * from hall_events; 
select hall_id,min(start_date), max(start_date) from hall_events group by hall_id;




create table sku 
(
sku_id int,
price_date date ,
price int
);
delete from sku;
insert into sku values 
(1,'2023-01-01',10)
,(1,'2023-02-15',15)
,(1,'2023-03-03',18)
,(1,'2023-03-27',15)
,(1,'2023-04-06',20);

select * from sku;
-- select *  from sku where day(price_date)=1;
with cte as (select *,
row_number() over(partition by sku_id,year(price_date),month(price_date) order by price_date desc) as rn from sku) 
select sku_id,price_date as next_month,price from sku where day(price_date)=1
union all
select sku_id, DATE_FORMAT(DATE_ADD(price_date, INTERVAL 1 MONTH), '%Y-%m-01') AS next_month ,price 
from cte where  rn =1 and DATE_FORMAT(DATE_ADD(price_date, INTERVAL 1 MONTH), '%Y-%m-01') not in (select price_date from sku where day(price_date)=1)
order by next_month;

Create table candidates(
id int primary key,
positions varchar(10) not null,
salary int not null);

-- test case 1:
insert into candidates values(1,'junior',5000);
insert into candidates values(2,'junior',7000);
insert into candidates values(3,'junior',7000);
insert into candidates values(4,'senior',10000);
insert into candidates values(5,'senior',30000);
insert into candidates values(6,'senior',20000);

-- test case 2:
insert into candidates values(20,'junior',10000);
insert into candidates values(30,'senior',15000);
insert into candidates values(40,'senior',30000);

-- test case 3:
insert into candidates values(1,'junior',15000);
insert into candidates values(2,'junior',15000);
insert into candidates values(3,'junior',20000);
insert into candidates values(4,'senior',60000);

-- test case 4:
insert into candidates values(10,'junior',10000);
insert into candidates values(40,'junior',10000);
insert into candidates values(20,'senior',15000);
insert into candidates values(30,'senior',30000);
insert into candidates values(50,'senior',15000);

set SQL_SAFE_updates=0;
delete  from candidates;
select * from candidates;

with running_cte as (select *, 
sum(salary) over(order by salary asc,id) as running_sum,
sum(salary) over(partition by positions order by salary asc,id ) as running_sum_positions
from candidates), 
senior_cte as (select count(*) as senior from running_cte where running_sum_positions<=50000 and positions='senior'),
junior_cte as (select count(*) as junior from running_cte where running_sum_positions<=50000 -(select sum(salary) from senior_cte) and positions='junior') 
-- select senior,junior from senior_cte,junior_cte
select 'senior' ,senior as no_of_employe from senior_cte
union all 
select 'junior', junior as no_of_employe from junior_cte;

create table family 
(
person varchar(5),
type varchar(10),
age int
);
delete from family ;
insert into family values ('A1','Adult',54)
,('A2','Adult',53),('A3','Adult',52),('A4','Adult',58),('A5','Adult',54),('C1','Child',20),('C2','Child',19),('C3','Child',22),('C4','Child',15);

with adult_cte as(select *, row_number() over(order by person) as rn from family where type='Adult'),
child_cte as (select *, row_number() over(order by person) as rn from family where type='Child')
select ac.person,cc.person from adult_cte as ac left join 
child_cte as cc on cc.rn =ac.rn;



create table company_revenue 
(
company varchar(100),
year int,
revenue int
);

insert into company_revenue values 
('ABC1',2000,100),('ABC1',2001,110),('ABC1',2002,120),('ABC2',2000,100),('ABC2',2001,90),('ABC2',2002,120)
,('ABC3',2000,500),('ABC3',2001,400),('ABC3',2002,600),('ABC3',2003,800);
 
with cte as ( select *, lag(revenue,1,0) over(partition by company order by year ) as last_month_revenue, 
 revenue-lag(revenue,1,0) over(partition by company order by year ) as profit,
 count(1) over(partition by company) as cnt
 from company_revenue) ,valid_company as (select company,cnt,count(1) as profit_count from cte where profit>0 group by company,cnt)
 select company from valid_company where cnt=profit_count;
 
 
 
 CREATE TABLE ordersss (
    order_id INT,
    order_date DATE,
    user_id INT
);


INSERT INTO ordersss (order_id,order_date,user_id) VALUES
(101, '2024-01-01', 1),
(102, '2024-01-05', 1),
(103, '2024-01-01', 2),
(104, '2024-01-20', 2),
(105, '2024-02-01', 3),
(106, '2024-02-03', 3),
(107, '2024-02-10', 3),
(108, '2024-03-01', 4),
(109, '2024-03-08', 4),
(110, '2024-04-01', 5),
(111, '2024-05-10', 6),
(112, '2024-05-10', 6);


with cte as (select *,row_number() over(partition by user_id order by order_date) as rn, count(order_id) over(partition by user_id) as cnt from ordersss),cte_1 as (
select order_id,order_date,user_id,lag(order_date) over(partition by user_id order by order_date) as prev_date from cte where rn<=2 and cnt=2)
select user_id from cte_1 where prev_date is not null and abs(datediff(order_date,prev_date))<=7;



select user_id from ordersss
group by user_id
having count(*)=2 and 
datediff(max(order_date),min(order_date))<=7;

 