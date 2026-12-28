select c.age_segment, count(distinct o.user_id) as customers from {{ ref('fct_orders') }} o join {{ ref('dim_customer') }} c using(user_id) group by 1
