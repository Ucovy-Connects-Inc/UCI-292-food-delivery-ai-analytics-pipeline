select o.date_day,r.city, count(*) as total_orders, count_if(o.status='DELIVERED') as delivered_orders,
sum(iff(o.status='DELIVERED',o.total_amount,0)) as gmv,
count_if(o.status='CANCELLED')/nullif(count(*),0) as cancellation_rate,
avg(iff(o.status='DELIVERED',o.total_amount,null)) as aov
from {{ ref('fct_orders') }} o join {{ ref('dim_restaurant') }} r using(restaurant_id)
group by 1,2
