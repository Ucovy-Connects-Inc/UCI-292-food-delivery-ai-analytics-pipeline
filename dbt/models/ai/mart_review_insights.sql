select r.restaurant_id,e.sentiment_label,e.topic,count(*) as review_count,avg(e.sentiment_score) as avg_sentiment_score
from {{ ref('stg_reviews') }} r join {{ source('ai','review_enriched') }} e on r.review_id=e.review_id and r.updated_at=e.source_updated_at
group by 1,2,3
