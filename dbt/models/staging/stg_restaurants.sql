with typed as (select
    try_to_number(restaurant_id, 38, 0) as restaurant_id,
    nullif(trim(name), '') as name,
    nullif(trim(city), '') as city,
    nullif(trim(cuisine), '') as cuisine,
    try_to_decimal(rating, 4,2) as rating,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','restaurants') }})
select * from typed
qualify row_number() over (partition by restaurant_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
