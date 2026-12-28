select restaurant_id, name as restaurant_name, city, cuisine, rating from {{ ref('stg_restaurants') }}
