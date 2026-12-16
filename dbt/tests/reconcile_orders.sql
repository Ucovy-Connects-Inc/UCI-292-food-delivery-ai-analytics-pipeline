with items as (select order_id,sum(line_amount) as item_total from {{ ref('fct_order_items') }} group by 1)
select o.order_id from {{ ref('fct_orders') }} o left join items i using(order_id)
where i.item_total is null or o.total_amount <> i.item_total
