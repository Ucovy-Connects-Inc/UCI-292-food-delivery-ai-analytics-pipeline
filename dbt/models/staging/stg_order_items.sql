with typed as (select
    try_to_number(order_item_id, 38, 0) as order_item_id,
    try_to_number(order_id, 38, 0) as order_id,
    try_to_number(food_id, 38, 0) as food_id,
    try_to_number(quantity, 38, 0) as quantity,
    try_to_decimal(unit_price, 12,2) as unit_price,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','order_items') }})
select * from typed
qualify row_number() over (partition by order_item_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
