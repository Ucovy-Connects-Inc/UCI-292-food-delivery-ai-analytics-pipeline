select r.city, count(*) as delivered_orders,
percentile_cont(0.5) within group(order by o.delivery_minutes) as p50_minutes,
percentile_cont(0.9) within group(order by o.delivery_minutes) as p90_minutes
from {{ ref('fct_orders') }} o join {{ ref('dim_restaurant') }} r using(restaurant_id)
where o.status='DELIVERED' and o.delivery_minutes is not null group by 1
