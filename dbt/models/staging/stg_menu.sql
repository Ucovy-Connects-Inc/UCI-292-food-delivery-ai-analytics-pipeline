with typed as (select
    try_to_number(menu_id, 38, 0) as menu_id,
    try_to_number(restaurant_id, 38, 0) as restaurant_id,
    try_to_number(food_id, 38, 0) as food_id,
    try_to_decimal(price, 12,2) as price,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','menu') }})
select * from typed
qualify row_number() over (partition by menu_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
