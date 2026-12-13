# Retail Data Warehouse ERD

## Overview

The retail data warehouse uses a star schema consisting of one fact table and three dimension tables.

## Entity Relationship Diagram

```mermaid
erDiagram
    DIM_CUSTOMERS ||--o{ FACT_ORDERS : has
    DIM_PRODUCTS ||--o{ FACT_ORDERS : contains
    DIM_DATE ||--o{ FACT_ORDERS : records

    DIM_CUSTOMERS {
        int customer_key PK
        int customer_id
        string customer_name
        string region
        string segment
        date signup_date
    }

    DIM_PRODUCTS {
        int product_key PK
        int product_id
        string product_name
        string category
        decimal unit_price
    }

    DIM_DATE {
        int date_key PK
        date full_date
        int day
        int month
        string month_name
        int quarter
        int year
    }

    FACT_ORDERS {
        bigint order_id
        int customer_key FK
        int product_key FK
        int date_key FK
        int quantity
        decimal unit_price
        decimal discount_rate
        decimal total_amount
        string order_status
        string sales_channel
    }
```

## Table Descriptions

### Fact Table

**fact_orders**

Contains measurable order transactions, including quantity, unit price, discount rate, and total amount.

### Dimension Tables

- **dim_customers:** Contains customer details such as name, region, segment, and signup date.
- **dim_products:** Contains product details such as product name, category, and unit price.
- **dim_date:** Contains calendar attributes derived from order dates.

## Data Grain

The grain of the fact table is one row per order, based on the structure of the provided orders dataset.

## Design Decision

A star schema was selected to simplify analytical queries and make reporting easier. Surrogate keys are used in the dimension tables to provide unique warehouse identifiers, while the original customer and product IDs are retained as business identifiers.