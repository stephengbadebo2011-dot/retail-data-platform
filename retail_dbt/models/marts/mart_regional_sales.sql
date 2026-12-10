select
    region,
    count(distinct order_id) as total_orders,
    sum(total_amount) as total_sales,
    avg(total_amount) as average_order_value
from {{ ref('int_customer_orders') }}
where order_status = 'Completed'
group by region
order by total_sales desc