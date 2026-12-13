
select
    product_id,
    product_name,
    sku,
    category_id,
    count(distinct order_id) as total_orders,
    sum(quantity) as units_sold,
    sum(item_total) as total_sales,
    avg(item_total) as average_item_value
from {{ ref('int_order_products') }}
where lower(order_status) = 'completed'
group by
    product_id,
    product_name,
    sku,
    category_id
