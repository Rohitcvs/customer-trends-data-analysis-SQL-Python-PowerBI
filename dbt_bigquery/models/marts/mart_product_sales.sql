-- One row per product, ranked by purchases within its category.
select
    category,
    item_purchased,
    count(*) as purchases,
    sum(purchase_amount) as revenue,
    round(avg(review_rating), 2) as avg_rating,
    round(safe_divide(countif(used_discount), count(*)), 4) as discount_rate,
    -- item_purchased breaks ties, so the ranking is the same on every run
    row_number() over (partition by category order by count(*) desc, item_purchased) as category_rank
from {{ ref('fct_purchases') }}
group by category, item_purchased
