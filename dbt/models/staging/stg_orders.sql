with typed as (select
    try_to_number(order_id, 38, 0) as order_id,
    try_to_number(user_id, 38, 0) as user_id,
    try_to_number(restaurant_id, 38, 0) as restaurant_id,
    try_to_timestamp_ntz(order_ts) as order_ts,
    try_to_timestamp_ntz(delivered_at) as delivered_at,
    upper(nullif(trim(status), '')) as status,
    upper(nullif(trim(payment_method), '')) as payment_method,
    try_to_decimal(total_amount, 12,2) as total_amount,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','orders') }})
select * from typed
qualify row_number() over (partition by order_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
