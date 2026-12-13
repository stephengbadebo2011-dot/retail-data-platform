
{{ config(materialized='table') }}

with date_range as (
    select
        generate_series(
            (select min(order_date)::date from {{ ref('stg_orders') }}),
            (select max(order_date)::date from {{ ref('stg_orders') }}),
            interval '1 day'
        )::date as date_day
)

select
    to_char(date_day, 'YYYYMMDD')::integer as date_key,
    date_day,
    extract(day from date_day)::integer as day,
    extract(month from date_day)::integer as month,
    to_char(date_day, 'Month') as month_name,
    extract(quarter from date_day)::integer as quarter,
    extract(year from date_day)::integer as year,
    to_char(date_day, 'Day') as day_name
from date_range
