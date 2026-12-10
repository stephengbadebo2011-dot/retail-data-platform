select
    o.order_id,
    o.order_date,
    o.customer_id,
    c.customer_name,
    c.region,
    c.segment,
    o.product_id,
    o.quantity,
    o.unit_price,
    o.discount_rate,
    o.total_amount,
    o.order_status,
    o.sales_channel
from {{ ref('stg_orders') }} as o
left join {{ ref('stg_customers') }} as c
    on o.customer_id = c.customer_id