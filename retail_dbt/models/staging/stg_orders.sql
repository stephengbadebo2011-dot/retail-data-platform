select
    order_id,
    order_date,
    customer_id,
    product_id,
    quantity,
    unit_price,
    discount_rate,
    total_amount,
    order_status,
    sales_channel
from {{ source('retail', 'orders') }}