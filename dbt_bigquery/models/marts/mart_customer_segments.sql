-- One row per customer segment, age group and subscription status.
select
    concat(customer_segment, ' | ', age_group, ' | ', if(is_subscriber, 'Subscriber', 'Non-subscriber')) as segment_key,
    customer_segment,
    age_group,
    is_subscriber,
    count(*) as purchases,
    sum(purchase_amount) as revenue,
    round(avg(purchase_amount), 2) as avg_purchase
from {{ ref('fct_purchases') }}
group by customer_segment, age_group, is_subscriber
