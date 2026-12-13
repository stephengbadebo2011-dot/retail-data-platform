select
    coalesce(a.state, 'Unknown') as region,
    a.country,
    count(distinct o.order_id) as total_orders,
    sum(o.total_amount) as total_sales,
    avg(o.total_amount) as average_order_value
from {{ ref('int_customer_orders') }} as o
left join {{ ref('stg_address') }} as a
    on o.shipping_address_id = a.address_id
where lower(o.order_status) = 'completed'
group by
    coalesce(a.state, 'Unknown'),
    a.country
