-- One row per purchase, cleaned the same way as the Python notebook.
with source as (
    select * from {{ source('shopping_raw', 'purchases') }}
),

with_median as (
    select
        *,
        percentile_cont(review_rating, 0.5) over (partition by category) as category_median_rating
    from source
)

select
    customer_id,
    age,
    -- Same cut points as the notebook's quartiles
    case
        when age <= 31 then 'Young Adult'
        when age <= 44 then 'Adult'
        when age <= 57 then 'Middle-aged'
        else 'Senior'
    end as age_group,
    gender,
    item_purchased,
    category,
    purchase_amount,
    location,
    season,
    cast(coalesce(review_rating, category_median_rating) as numeric) as review_rating,
    review_rating is null as is_rating_filled,
    subscription_status = 'Yes' as is_subscriber,
    shipping_type,
    discount_applied = 'Yes' as used_discount,
    previous_purchases,
    payment_method
from with_median
