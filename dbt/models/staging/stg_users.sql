with typed as (select
    try_to_number(user_id, 38, 0) as user_id,
    nullif(trim(name), '') as name,
    nullif(trim(city), '') as city,
    try_to_number(age, 38, 0) as age,
    try_to_timestamp_ntz(updated_at) as updated_at,
    source_file, source_row, loaded_at
from {{ source('raw','users') }})
select * from typed
qualify row_number() over (partition by user_id order by updated_at desc nulls last, loaded_at desc, source_file desc, source_row desc)=1
