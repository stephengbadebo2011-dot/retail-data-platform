
select
    o.order_id,
    o.order_date,
    o.customer_id,
    oi.order_item_id,
    oi.product_id,
    p.product_name,
    p.sku,
    p.category_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    (oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))
        as item_total,
    o.status as order_status
from {{ ref('stg_orders') }} as o
inner join {{ ref('stg_order_items') }} as oi
    on o.order_id = oi.order_id
left join {{ ref('stg_products') }} as p
    on oi.product_id = p.product_id
