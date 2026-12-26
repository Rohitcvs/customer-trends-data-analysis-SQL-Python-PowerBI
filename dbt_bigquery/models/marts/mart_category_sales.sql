-- One row per category.
select
    category,
    count(*) as purchases,
    sum(purchase_amount) as revenue,
    round(avg(purchase_amount), 2) as avg_purchase,
    round(avg(review_rating), 2) as avg_rating,
    round(safe_divide(countif(used_discount), count(*)), 4) as discount_rate,
    round(safe_divide(sum(purchase_amount), sum(sum(purchase_amount)) over ()), 4) as revenue_share
from {{ ref('fct_purchases') }}
group by category
