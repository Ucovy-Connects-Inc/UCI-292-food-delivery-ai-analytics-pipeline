{{ config(materialized='incremental', unique_key='order_item_id', incremental_strategy='merge', on_schema_change='fail') }}
select s.*, quantity * unit_price as line_amount from {{ ref('stg_order_items') }} s
{% if is_incremental() %}
where not exists (select 1 from {{ this }} t where t.order_item_id=s.order_item_id and t.updated_at >= s.updated_at)
{% endif %}
