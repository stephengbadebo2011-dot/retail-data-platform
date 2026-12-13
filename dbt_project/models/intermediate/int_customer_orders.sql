
select
    o.order_id,
    o.order_date,
    o.customer_id,
    o.shipping_address_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    o.status as order_status,
    o.total_amount,
    o.created_at as order_created_at,
    o.updated_at as order_updated_at
from {{ ref('stg_orders') }} as o
left join {{ ref('stg_customers') }} as c
    on o.customer_id = c.customer_id
