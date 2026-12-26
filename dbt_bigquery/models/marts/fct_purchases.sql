-- One row per purchase, with the customer segment used in every report.
select
    *,
    case
        when previous_purchases = 1 then 'New'
        when previous_purchases between 2 and 10 then 'Returning'
        else 'Loyal'
    end as customer_segment
from {{ ref('stg_purchases') }}
