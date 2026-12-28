select food_id, name as food_name, dietary_type from {{ ref('stg_food') }}
