CREATE TABLE customers (
    id BINARY(16) PRIMARY KEY,
    name VARCHAR(160) NOT NULL,
    email VARCHAR(254),
    phone VARCHAR(40),
    address VARCHAR(500),
    active BOOLEAN NOT NULL
);

CREATE TABLE sales_orders (
    id BINARY(16) PRIMARY KEY,
    customer_id BINARY(16) NOT NULL,
    warehouse_id BINARY(16) NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_sales_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE sales_order_items (
    id BINARY(16) PRIMARY KEY,
    sales_order_id BINARY(16) NOT NULL,
    product_id BINARY(16) NOT NULL,
    quantity BIGINT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(19,2) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT uk_sales_order_product UNIQUE (sales_order_id, product_id),
    CONSTRAINT fk_sales_items_order FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id)
);

CREATE INDEX idx_sales_orders_customer ON sales_orders(customer_id);
CREATE INDEX idx_sales_orders_status ON sales_orders(status);
