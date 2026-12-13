{{ config(materialized='table') }}

select
    row_number() over (order by customer_id) as customer_key,
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    signup_date,
    is_active
from {{ ref('stg_customers') }}
