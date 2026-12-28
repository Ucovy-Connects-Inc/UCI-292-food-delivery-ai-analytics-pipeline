with sales as (select restaurant_id, count(*) as total_orders,
sum(iff(status='DELIVERED',total_amount,0)) as revenue, avg(delivery_minutes) as avg_delivery_minutes from {{ ref('fct_orders') }} group by 1),
ratings as (select restaurant_id, avg(rating) as avg_review_rating from {{ ref('stg_reviews') }} group by 1)
select r.restaurant_id,r.restaurant_name,r.city,s.total_orders,s.revenue,s.avg_delivery_minutes,a.avg_review_rating
from {{ ref('dim_restaurant') }} r join sales s using(restaurant_id) left join ratings a using(restaurant_id)
