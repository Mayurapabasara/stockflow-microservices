CREATE TABLE purchase_orders (
    id BINARY(16) PRIMARY KEY,
    supplier_id BINARY(16) NOT NULL,
    warehouse_id BINARY(16) NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at DATETIME(6) NOT NULL
);

CREATE TABLE purchase_order_items (
    id BINARY(16) PRIMARY KEY,
    purchase_order_id BINARY(16) NOT NULL,
    product_id BINARY(16) NOT NULL,
    quantity BIGINT NOT NULL CHECK (quantity > 0),
    received_quantity BIGINT NOT NULL DEFAULT 0 CHECK (received_quantity >= 0 AND received_quantity <= quantity),
    unit_price DECIMAL(19,2) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT uk_purchase_order_product UNIQUE (purchase_order_id, product_id),
    CONSTRAINT fk_purchase_items_order FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(id)
);

CREATE INDEX idx_purchase_orders_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_purchase_orders_status ON purchase_orders(status);
