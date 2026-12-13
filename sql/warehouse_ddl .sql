CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS staging.customers (
    customer_id BIGINT PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(50),
    signup_date DATE,
    is_active BOOLEAN,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.addresses (
    address_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    address_type VARCHAR(50),
    address_line VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(30),
    is_default BOOLEAN,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.categories (
    category_id BIGINT PRIMARY KEY,
    category_name VARCHAR(150),
    description TEXT,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.products (
    product_id BIGINT PRIMARY KEY,
    category_id BIGINT,
    sku VARCHAR(100),
    product_name VARCHAR(255),
    unit_price NUMERIC(14, 2),
    cost_price NUMERIC(14, 2),
    is_active BOOLEAN,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.orders (
    order_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    shipping_address_id BIGINT,
    order_date TIMESTAMP,
    status VARCHAR(50),
    total_amount NUMERIC(14, 2),
    created_at TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staging.order_items (
    order_item_id BIGINT PRIMARY KEY,
    order_id BIGINT,
    product_id BIGINT,
    quantity INTEGER,
    unit_price NUMERIC(14, 2),
    discount_pct NUMERIC(8, 6)
);

CREATE TABLE IF NOT EXISTS staging.payments (
    payment_id BIGINT PRIMARY KEY,
    order_id BIGINT,
    payment_method VARCHAR(100),
    payment_status VARCHAR(50),
    amount NUMERIC(14, 2)
);

CREATE INDEX IF NOT EXISTS idx_addresses_customer_id
    ON staging.addresses (customer_id);

CREATE INDEX IF NOT EXISTS idx_products_category_id
    ON staging.products (category_id);

CREATE INDEX IF NOT EXISTS idx_orders_customer_id
    ON staging.orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_order_date
    ON staging.orders (order_date);

CREATE INDEX IF NOT EXISTS idx_order_items_order_id
    ON staging.order_items (order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id
    ON staging.order_items (product_id);

CREATE INDEX IF NOT EXISTS idx_payments_order_id
    ON staging.payments (order_id);
