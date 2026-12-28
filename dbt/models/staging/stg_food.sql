with typed as (select
    try_to_number(food_id, 38, 0) as food_id,
    nullif(trim(name), '') as name,
    upper(nullif(trim(dietary_type), '')) as dietary_type,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','food') }})
select * from typed
qualify row_number() over (partition by food_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
