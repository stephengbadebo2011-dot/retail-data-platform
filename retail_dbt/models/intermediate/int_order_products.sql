select
    o.order_id,
    o.order_date,
    o.customer_id,
    o.product_id,
    p.product_name,
    p.category,
    o.quantity,
    o.unit_price,
    o.discount_rate,
    o.total_amount,
    o.order_status,
    o.sales_channel
from {{ ref('stg_orders') }} as o
left join {{ ref('stg_products') }} as p
    on o.product_id = p.product_id