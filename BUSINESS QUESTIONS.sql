--business questions:

--Question 1 — What is the average fare, average tip, average distance, and total number of trips overall?

SELECT
    p.payment_name,
    ROUND(AVG(t.fare_amount)::numeric, 2)   AS avg_fare,
    ROUND(AVG(t.tip_amount)::numeric, 2)    AS avg_tip,
    ROUND(AVG(t.trip_distance)::numeric, 2) AS avg_distance,
    COUNT(*)                                 AS number_of_trips
FROM yellow_trips t
JOIN payment_type_lookup p ON t.payment_type = p.payment_type
WHERE t.fare_amount BETWEEN 0 AND 500
  AND t.trip_distance BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount >= 0
GROUP BY p.payment_name
ORDER BY number_of_trips DESC;

--Question 2 — Which payment type earns the most tips?


SELECT
    p.payment_name,
    ROUND(AVG(t.tip_amount)::numeric, 2)    AS avg_tip,
    ROUND(AVG(t.trip_distance)::numeric, 2) AS avg_dist
    COUNT(*)                                 AS number_of_trips
FROM yellow_trips t
JOIN payment_type_lookup p ON t.payment_type = p.payment_type
WHERE t.fare_amount BETWEEN 0 AND 500
  AND t.trip_distance BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount >= 0
GROUP BY p.payment_name
ORDER BY number_of_trips DESC;

--Question 3:Are there payment type codes in yellow_trips that do NOT exist in the lookup table?

SELECT DISTINCT t.payment_type
FROM yellow_trips t
LEFT JOIN payment_type_lookup p ON t.payment_type = p.payment_type
WHERE p.payment_type IS NULL;


--Question 4:Which pickup locations generate the most revenue? Show top 10

--before downloading zone table: 

SELECT "PULocationID",
       ROUND(SUM(fare_amount)::numeric, 2)            AS total_fare,
       RANK() OVER (ORDER BY SUM(fare_amount) DESC)   AS rank_position
FROM yellow_trips t
WHERE t.fare_amount     BETWEEN 0 AND 500
  AND t.trip_distance   BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount      >= 0
GROUP BY "PULocationID"
ORDER BY rank_position
LIMIT 10;

--after downloading zone table

SELECT
    z."Zone",
    z."Borough",
    ROUND(SUM(t.fare_amount)::numeric, 2)           AS total_fare,
    RANK() OVER (ORDER BY SUM(t.fare_amount) DESC)  AS rank_position
FROM yellow_trips t
JOIN taxi_zones z ON t."PULocationID" = z."LocationID"
WHERE t.fare_amount     BETWEEN 0 AND 500
  AND t.trip_distance   BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount      >= 0
GROUP BY z."Zone", z."Borough"
ORDER BY rank_position
LIMIT 10;

--Question 5: Show each month's total fare revenue, the previous month's revenue, and the difference between them. Order by month.

with monthly as(
select 
extract(month from tpep_pickup_datetime) as month,
round(sum(fare_amount):: numeric, 2)as total_fare
from yellow_trips
 WHERE fare_amount     BETWEEN 0 AND 500
 AND trip_distance   BETWEEN 0 AND 100
 AND passenger_count BETWEEN 1 AND 6
 AND tip_amount      >= 0
group by month)
select month,
total_fare,
lag(total_fare) over (order by month) as prev_month,
total_fare - lag(total_fare) over (order by month)as change
from monthly
order by month;

--Question 6:Show each month's revenue AND the cumulative (running) total revenue from January up to that month.

with monthly as(
select 
extract(month from tpep_pickup_datetime) as month,
round(sum(fare_amount):: numeric, 2)as total_fare
from yellow_trips
WHERE fare_amount     BETWEEN 0 AND 500
 AND trip_distance   BETWEEN 0 AND 100
 AND passenger_count BETWEEN 1 AND 6
 AND tip_amount      >= 0
group by month)

select month,
total_fare,
SUM(total_fare)OVER (ORDER BY month) as running_total
from monthly
order by month;

--Question 7:Show total fare revenue broken down by borough. Include a grand total row at the bottom. Use the taxi_zones table to get borough names.

select ROUND(sum(fare_amount)::NUMERIC,2)as total_fare_revenue,
z."Borough"
from yellow_trips t
inner join taxi_zones z
on t."PULocationID"= z."LocationID"
WHERE t.fare_amount     BETWEEN 0 AND 500
  AND t.trip_distance   BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount      >= 0
group by rollup (z."Borough");

--Question 8:Find trips where the pickup borough and dropoff borough are the same. Show the borough name, total trips, and average fare. Only show boroughs with more than 10,000 such trips.

select PU."Borough" AS borough,
count(*) as total_trips,
round(avg(t.fare_amount)::numeric,2)as avg_fare
from yellow_trips t
join taxi_zones pu
on t."PULocationID"=pu."LocationID"
join taxi_zones dr
on t."DOLocationID"=dr."LocationID"
where pu."Borough"=dr."Borough"
and t.fare_amount between 0 and 500
and t.trip_distance between 0 and 100
and t. passenger_count between 1 and 6
and t.tip_amount >= 0
group by pu."Borough"
having count (*)>10000
order by total_trips desc;

--Question 9: compare each trip's tip against the average tip for its payment type. 
select 
p.payment_type ,
p.payment_name,
t.trip_distance,
t.tip_amount,
sub.avg_tip
from yellow_trips t
join payment_type_lookup p
on t.payment_type = p.payment_type
join(
select payment_type,
avg(tip_amount) as avg_tip
from yellow_trips
where tip_amount>=0
group by payment_type)
as sub 
on t.payment_type=sub.payment_type
where t.tip_amount >sub.avg_tip
and t.fare_amount between 0 and 500
and t.trip_distance between 0 and 100
and t. passenger_count between 1 and 6
and t.tip_amount >= 0
limit 100;

--Question 10:Compare total revenue this year vs the same period last year. Show each month, revenue this year, revenue last year, and the difference.
with monthly as(
select extract (month from tpep_pickup_datetime)as month,
round(sum(fare_amount)::numeric,2) as total_revenue
from yellow_trips
where tpep_pickup_datetime>= '2025-01-01'
and tpep_pickup_datetime < '2026-01-01'
and fare_amount between 0 and 500
and trip_distance between 0 and 100
and passenger_count between 1 and 6
group by month)
select
month,
total_revenue,
lag(total_revenue)over(order by month) as prev_month_revenue,
ROUND((total_revenue - LAG(total_revenue) OVER (ORDER BY month))::numeric, 2) AS difference
FROM monthly
ORDER BY month;


--EXPORT MONTHLY REVENUE 
WITH monthly AS (
    SELECT
        EXTRACT(MONTH FROM tpep_pickup_datetime) AS month,
        ROUND(SUM(fare_amount)::numeric, 2)      AS total_revenue
    FROM yellow_trips
    WHERE tpep_pickup_datetime >= '2025-01-01'
      AND tpep_pickup_datetime <  '2026-01-01'
      AND fare_amount     BETWEEN 0 AND 500
      AND trip_distance   BETWEEN 0 AND 100
      AND passenger_count BETWEEN 1 AND 6
    GROUP BY month
)
SELECT month, total_revenue
FROM monthly
ORDER BY month;

--export borough revenue

SELECT
    pu."Borough"                           AS borough,
    COUNT(*)                               AS total_trips,
    ROUND(SUM(t.fare_amount)::numeric, 2)  AS total_revenue,
    ROUND(AVG(t.fare_amount)::numeric, 2)  AS avg_fare
FROM yellow_trips t
JOIN taxi_zones pu ON t."PULocationID" = pu."LocationID"
WHERE t.fare_amount     BETWEEN 0 AND 500
  AND t.trip_distance   BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount      >= 0
  AND pu."Borough"      NOT IN ('Unknown', 'N/A')
GROUP BY pu."Borough"
ORDER BY total_revenue DESC;

--Export payment type breakdown

SELECT
    p.payment_name,
    COUNT(*)                              AS total_trips,
    ROUND(SUM(t.fare_amount)::numeric, 2) AS total_revenue,
    ROUND(AVG(t.tip_amount)::numeric, 2)  AS avg_tip
FROM yellow_trips t
JOIN payment_type_lookup p ON t.payment_type = p.payment_type
WHERE t.fare_amount     BETWEEN 0 AND 500
  AND t.trip_distance   BETWEEN 0 AND 100
  AND t.passenger_count BETWEEN 1 AND 6
  AND t.tip_amount      >= 0
GROUP BY p.payment_name
ORDER BY total_trips DESC;

--Export hourly trips

SELECT
    EXTRACT(HOUR FROM tpep_pickup_datetime) AS hour,
    COUNT(*)                                AS total_trips,
    ROUND(AVG(t.fare_amount)::numeric, 2)   AS avg_fare
FROM yellow_trips t
WHERE tpep_pickup_datetime >= '2025-01-01'
  AND tpep_pickup_datetime <  '2026-01-01'
  AND fare_amount     BETWEEN 0 AND 500
  AND trip_distance   BETWEEN 0 AND 100
  AND passenger_count BETWEEN 1 AND 6
GROUP BY hour
ORDER BY hour;




