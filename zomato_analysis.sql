use zomato;
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM restaurants;


-- Revenue Analysis ------------------------------------------------------------------------------------------------------
-- 1. What is the total revenue?
select sum(order_amount) as total_revenue from orders
where order_status = "Delivered";

-- 2. What is the monthly revenue trend?
SELECT 
    DATE_FORMAT(order_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(order_amount), 2) AS total_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_timestamp, '%Y-%m')
ORDER BY order_month ASC;

-- 3. Which city contributes the highest revenue?
select c.city,ROUND(SUM(o.order_amount), 2) AS total_revenue
from customers c
inner join orders o
on c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
group by c.city 
order by SUM(order_amount) DESC;

-- 4. Which payment mode generates the most revenue?
select payment_mode,SUM(order_amount) as most_revneue
from orders 
where order_status = "Delivered"
group by payment_mode
order by  SUM(order_amount) desc;

-- 5. What is the Average Order Value (AOV)?
select round(avg(order_amount),2) as AOV from orders
where order_status = 'Delivered';

-- Customer Analysis  ------------------------------------------------------------------------------------------------------
-- 1. Who are the top 20 customers by revenue?

select c.customer_id,c.customer_name,sum(o.order_amount) as top_most_revenue
from customers c
inner join orders o 
on c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
group by c.customer_id,c.customer_name
order by sum(o.order_amount) desc
limit 20;

-- Step 1 (CTE 1): Har customer ka total revenue jodo
WITH customer_revenue AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        SUM(o.order_amount) AS total_revenue
    FROM customers c
    INNER JOIN orders o 
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
),
-- Step 2 (CTE 2): Sabko revenue ke hisaab se Rank do
ranked_customers AS (
    SELECT 
        customer_id,
        customer_name,
        total_revenue,
        DENSE_RANK() OVER(ORDER BY total_revenue DESC) AS rnk
    FROM customer_revenue
)
-- Step 3 (Final SELECT): Sirf Top 20 ko filter karo
SELECT *
FROM ranked_customers
WHERE rnk <= 20;

-- 2. What percentage of revenue comes from top customers?
WITH customer_rev AS (
    SELECT 
        customer_id,
        SUM(order_amount) AS total_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
, top_20_customers as (
select customer_id,total_revenue from customer_rev
order by total_revenue desc
limit 20
)
SELECT 
    ROUND(
        (SELECT SUM(total_revenue) FROM top_20_customers) * 100.0 / 
        (SELECT SUM(total_revenue) FROM customer_rev), 
        2
    ) AS top_20_revenue_pct;
    
-- 3. Which acquisition channel brings the highest-value customers?

SELECT 
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    Round(SUM(o.order_amount),2) AS total_revenue,
    ROUND(SUM(o.order_amount) / COUNT(DISTINCT c.customer_id), 2) AS avg_revenue_per_customer
FROM customers c
INNER JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.acquisition_channel
ORDER BY avg_revenue_per_customer DESC;

-- 4.How many repeat customers do we have?

with repaeat_customers as (
select customer_id, count(order_id) as total_orders from orders
where order_status = "Delivered" 
group by customer_id
having count(order_id) >1
)
select count(*) as total_repeat_customers
from repaeat_customers;

-- Restaurant Performance  ------------------------------------------------------------------------------------------------------

-- 1. Which restaurants generate the highest revenue?
select r.restaurant_id,r.restaurant_name,sum(o.order_amount) as total_revenue
from orders o
inner join restaurants r
on o.restaurant_id = r.restaurant_id
where o.order_status = 'Delivered'
group by r.restaurant_id,r.restaurant_name
order by sum(o.order_amount) desc;

-- 2. Which restaurants receive the most orders?
select r.restaurant_id,r.restaurant_name, count(o.order_id) as total_order
from orders o
inner join restaurants r
on o.restaurant_id = r.restaurant_id 
where o.order_status = 'Delivered'
group by r.restaurant_id,r.restaurant_name
order by count(o.order_id) desc;

-- 3. Which cuisines are most popular? 

SELECT 
    r.cuisine, 
    COUNT(o.order_id) AS total_orders
FROM restaurants r
INNER JOIN orders o 
    ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY r.cuisine
ORDER BY total_orders DESC; 

-- 4. Do highly-rated restaurants generate more revenue? 
select r.restaurant_id,r.restaurant_name, round(sum(order_amount),2) as total_amount,r.avg_rating
from orders o 
inner join restaurants r
on r.restaurant_id = o.restaurant_id
where o.order_status = 'Delivered'
group by r.restaurant_id,r.restaurant_name,r.avg_rating
order by total_amount desc,r.avg_rating desc;

--  2nd option answer
SELECT 
    CASE 
        WHEN r.avg_rating >= 4.0 THEN 'High Rated (4.0+)'
        ELSE 'Below 4.0'
    END AS rating_category,
    COUNT(DISTINCT r.restaurant_id) AS total_restaurants,
    ROUND(SUM(o.order_amount), 2) AS total_revenue,
    ROUND(SUM(o.order_amount) / COUNT(DISTINCT r.restaurant_id), 2) AS avg_revenue_per_restaurant
FROM orders o
INNER JOIN restaurants r
    ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY rating_category
ORDER BY total_revenue DESC;

-- 5. Last 5 Restaurant
SELECT 
    r.restaurant_id,
    r.restaurant_name, 
    ROUND(SUM(o.order_amount), 2) AS total_revenue
FROM restaurants r
INNER JOIN orders o 
    ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY total_revenue ASC
LIMIT 5;

-- 2nd option ans
SELECT 
    restaurant_id, 
    restaurant_name
FROM restaurants
ORDER BY restaurant_id DESC
LIMIT 5;

-- Coupon Analysis ----------------------------------------------------------------------------------------------------------------------------

-- 1. What percentage of orders use coupons? 

SELECT 
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN discount_amount > 0 THEN 1 END) AS coupon_orders,
    ROUND(
        COUNT(CASE WHEN discount_amount > 0 THEN 1 END) * 100.0 / COUNT(*),
        2
    ) AS coupon_usage_pct
FROM orders
WHERE order_status = 'Delivered';

-- 2. Do coupon users spend more than non-coupon users? 

SELECT 
    CASE 
        WHEN discount_amount > 0 THEN 'Coupon Used'
        ELSE 'No Coupon'
    END AS coupon_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_amount), 2) AS avg_order_value,
    ROUND(SUM(order_amount), 2) AS total_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY coupon_status;

-- 3. Which city uses the most coupons?

select c.city,
count(case when o.discount_amount >0 then 1 end)
 as used_coupon , round(sum(o.order_amount),2) as total_amount from customers c
inner join orders o 
on c.customer_id = o.customer_id
 WHERE o.order_status = 'Delivered'
 group by c.city
 order by sum(o.order_amount) desc;
 
--  4. Are coupons helping customer retention? 
WITH customer_summary AS (
    SELECT 
        customer_id,
        COUNT(*) AS total_orders,
        MAX(CASE WHEN discount_amount > 0 THEN 1 ELSE 0 END) AS used_coupon_flag
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN used_coupon_flag = 1 THEN 'Coupon User'
        ELSE 'Non-Coupon User'
    END AS customer_type,
    COUNT(*) AS total_customers,
    COUNT(CASE WHEN total_orders > 1 THEN 1 END) AS repeat_customers,
    ROUND(
        COUNT(CASE WHEN total_orders > 1 THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS retention_rate_pct
FROM customer_summary
GROUP BY customer_type;

-- Cancellation & Refund Analysis ---------------------------------------------------------------------------------------------------------------------------

-- 1. What is the cancellation rate? 

SELECT 
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) AS cancelled_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS cancellation_rate_pct
FROM orders;

-- 2. What is the refund rate?

SELECT 
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN order_status = 'Refunded' THEN 1 END) AS refunded_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'Refunded' THEN 1 END) * 100.0 / COUNT(*), 
        2
    ) AS refund_rate_pct
FROM orders;

-- 3. How much revenue is lost due to cancellations?
SELECT 
    COUNT(*) AS cancelled_orders,
    ROUND(SUM(order_amount), 2) AS lost_revenue
FROM orders
WHERE order_status = 'Cancelled';


 -- 4. Which restaurants have the highest cancellation rate?
SELECT 
    r.restaurant_id,
    r.restaurant_name,
    COUNT(o.order_id) AS total_orders,
    COUNT(CASE WHEN o.order_status = 'Cancelled' THEN 1 END) AS cancelled_orders,
    ROUND(
        COUNT(CASE WHEN o.order_status = 'Cancelled' THEN 1 END) * 100.0 / COUNT(o.order_id), 
        2
    ) AS cancellation_rate_pct
FROM restaurants r
INNER JOIN orders o 
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY cancellation_rate_pct DESC;

-- Customer Churn Analysis -------------------------------------------------------------------------------------------------------------------------------------------

-- 1. How many customers have churned? 
SELECT 
    COUNT(*) AS churned_customers
FROM (
    SELECT 
        customer_id,
        MAX(order_timestamp) AS last_order_date
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
    HAVING MAX(order_timestamp) < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY)
) AS t;

-- 2. What is the churn rate? 
SELECT 
    COUNT(*) AS total_customers,
    COUNT(CASE 
        WHEN last_order_date < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY) 
        THEN 1 
    END) AS churned_customers,
    ROUND(
        COUNT(CASE 
            WHEN last_order_date < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY) 
            THEN 1 
        END) * 100.0 / COUNT(*), 
        2
    ) AS churn_rate_pct
FROM (
    SELECT 
        customer_id,
        MAX(order_timestamp) AS last_order_date
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
) AS t;


-- 3. Which city has the highest churn? 
SELECT 
    city,
    COUNT(*) AS total_customers,
    COUNT(CASE 
        WHEN last_order_date < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY) 
        THEN 1 
    END) AS churned_customers,
    ROUND(
        COUNT(CASE 
            WHEN last_order_date < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY) 
            THEN 1 
        END) * 100.0 / COUNT(*), 
        2
    ) AS churn_rate_pct
FROM (
    SELECT 
        c.customer_id,
        c.city,
        MAX(o.order_timestamp) AS last_order_date
    FROM customers c
    INNER JOIN orders o 
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.city
) AS t
GROUP BY city
ORDER BY churn_rate_pct DESC;

-- 4. How much revenue is lost due to churn?

SELECT 
    COUNT(*) AS churned_customers,
    ROUND(SUM(total_spent), 2) AS revenue_from_churned_customers
FROM (
    SELECT 
        customer_id,
        SUM(order_amount) AS total_spent,
        MAX(order_timestamp) AS last_order_date
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
    HAVING MAX(order_timestamp) < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY)
) AS t;

-- 5. Who are the high-value churned customers? 
SELECT 
    c.customer_id,
    c.customer_name,
    c.city,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.order_amount), 2) AS total_spent,
    MAX(o.order_timestamp) AS last_order_date
FROM customers c
INNER JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.city
HAVING MAX(o.order_timestamp) < DATE_SUB((SELECT MAX(order_timestamp) FROM orders), INTERVAL 60 DAY)
ORDER BY total_spent DESC
LIMIT 10;



 














    
    
    





















