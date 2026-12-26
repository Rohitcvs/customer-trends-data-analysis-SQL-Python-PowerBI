-- Every mart must add up to exactly the same purchases and revenue as the raw file. Returns the ones that don't.
with source as (
    select count(*) as purchases, sum(purchase_amount) as revenue
    from {{ source('shopping_raw', 'purchases') }}
),

marts as (
    select 'fct_purchases' as mart, count(*) as purchases, sum(purchase_amount) as revenue
    from {{ ref('fct_purchases') }}
    {% for mart in ['mart_category_sales', 'mart_product_sales', 'mart_customer_segments'] %}
    union all
    select '{{ mart }}', sum(purchases), sum(revenue) from {{ ref(mart) }}
    {% endfor %}
)

select marts.*
from marts
cross join source
where marts.purchases != source.purchases or marts.revenue != source.revenue
