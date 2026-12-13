
{{ config(materialized='table') }}

select
    oi.order_item_id,
    oi.order_id,
    dc.customer_key,
    dp.product_key,
    dd.date_key,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.quantity * oi.unit_price *
        (1 - coalesce(oi.discount_pct, 0) / 100.0) as sales_amount

from {{ ref('stg_order_items') }} oi

inner join {{ ref('stg_orders') }} o
    on oi.order_id = o.order_id

left join {{ ref('dim_customer') }} dc
    on o.customer_id = dc.customer_id

left join {{ ref('dim_product') }} dp
    on oi.product_id = dp.product_id

left join {{ ref('dim_date') }} dd
    on o.order_date::date = dd.date_day
