-- The dbt numbers must equal the ones the MySQL and Power BI versions already published. Returns any that differ.
with checks as (
    select 'purchases' as metric, cast(count(*) as numeric) as actual, numeric '3900' as expected from {{ ref('fct_purchases') }}
    union all
    select 'revenue' as metric, cast(sum(purchase_amount) as numeric) as actual, numeric '233081' as expected from {{ ref('fct_purchases') }}
    union all
    select 'revenue from men' as metric, cast(sum(if(gender = 'Male', purchase_amount, 0)) as numeric) as actual, numeric '157890' as expected from {{ ref('fct_purchases') }}
    union all
    select 'subscriber average' as metric, cast(round(avg(if(is_subscriber, purchase_amount, null)), 2) as numeric) as actual, numeric '59.49' as expected from {{ ref('fct_purchases') }}
    union all
    select 'non-subscriber average' as metric, cast(round(avg(if(not is_subscriber, purchase_amount, null)), 2) as numeric) as actual, numeric '59.87' as expected from {{ ref('fct_purchases') }}
    union all
    select 'express average' as metric, cast(round(avg(if(shipping_type = 'Express', purchase_amount, null)), 2) as numeric) as actual, numeric '60.48' as expected from {{ ref('fct_purchases') }}
    union all
    select 'standard average' as metric, cast(round(avg(if(shipping_type = 'Standard', purchase_amount, null)), 2) as numeric) as actual, numeric '58.46' as expected from {{ ref('fct_purchases') }}
    union all
    select 'discounted purchases' as metric, cast(countif(used_discount) as numeric) as actual, numeric '1677' as expected from {{ ref('fct_purchases') }}
    union all
    select 'filled ratings' as metric, cast(countif(is_rating_filled) as numeric) as actual, numeric '37' as expected from {{ ref('fct_purchases') }}
    union all
    select 'new customers' as metric, cast(countif(customer_segment = 'New') as numeric) as actual, numeric '83' as expected from {{ ref('fct_purchases') }}
    union all
    select 'returning customers' as metric, cast(countif(customer_segment = 'Returning') as numeric) as actual, numeric '701' as expected from {{ ref('fct_purchases') }}
    union all
    select 'loyal customers' as metric, cast(countif(customer_segment = 'Loyal') as numeric) as actual, numeric '3116' as expected from {{ ref('fct_purchases') }}
)

select * from checks where actual != expected
