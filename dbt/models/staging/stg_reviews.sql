with typed as (select
    try_to_number(review_id, 38, 0) as review_id,
    try_to_number(order_id, 38, 0) as order_id,
    try_to_number(restaurant_id, 38, 0) as restaurant_id,
    try_to_number(rating, 38, 0) as rating,
    nullif(trim(comment), '') as comment,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','reviews') }})
select * from typed
qualify row_number() over (partition by review_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
