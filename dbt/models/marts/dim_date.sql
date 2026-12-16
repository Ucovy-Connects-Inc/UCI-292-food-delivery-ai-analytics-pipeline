select distinct to_date(order_ts) as date_day, year(order_ts) as year_number, month(order_ts) as month_number, dayofweekiso(order_ts) as weekday from {{ ref('stg_orders') }}
