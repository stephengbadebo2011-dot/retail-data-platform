
select
    customer_id,
    first_name,
    last_name,
    email,
    count(distinct order_id) as total_orders,
    sum(total_amount) as total_spent,
    avg(total_amount) as average_order_value,
    min(order_date) as first_order_date,
    max(order_date) as last_order_date
from {{ ref('int_customer_orders') }}
where order_status = 'completed'
group by
    customer_id,
    first_name,
    last_name,
    email
