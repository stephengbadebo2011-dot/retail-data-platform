select
    product_id,
    product_name,
    category,
    count(distinct order_id) as total_orders,
    sum(quantity) as units_sold,
    sum(total_amount) as total_sales,
    avg(total_amount) as average_order_value
from {{ ref('int_order_products') }}
where order_status = 'Completed'
group by
    product_id,
    product_name,
    category
order by total_sales desc