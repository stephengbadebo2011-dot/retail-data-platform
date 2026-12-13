select
    date_trunc('month', order_date::date)::date as sales_month,
    count(distinct order_id) as total_orders,
    sum(total_amount) as total_sales,
    avg(total_amount) as average_order_value
from {{ ref('int_customer_orders') }}
where lower(order_status) = 'completed'
group by
    date_trunc('month', order_date::date)::date
order by sales_month
