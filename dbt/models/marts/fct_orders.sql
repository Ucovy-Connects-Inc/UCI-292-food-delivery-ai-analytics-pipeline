{{ config(materialized='incremental', unique_key='order_id', incremental_strategy='merge', on_schema_change='fail') }}
select s.*, to_date(order_ts) as date_day, iff(status='DELIVERED', datediff('minute',order_ts,delivered_at),null) as delivery_minutes from {{ ref('stg_orders') }} s
{% if is_incremental() %}
where not exists (select 1 from {{ this }} t where t.order_id=s.order_id and t.updated_at >= s.updated_at)
{% endif %}
