CREATE TABLE stock_reservations (
    id BINARY(16) PRIMARY KEY,
    product_id BINARY(16) NOT NULL,
    warehouse_id BINARY(16) NOT NULL,
    quantity BIGINT NOT NULL CHECK (quantity > 0),
    reference_id VARCHAR(100) NOT NULL,
    status VARCHAR(32) NOT NULL,
    expires_at DATETIME(6),
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_stock_reservations_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT
);

CREATE INDEX idx_stock_reservations_product_id ON stock_reservations(product_id);
CREATE INDEX idx_stock_reservations_warehouse_id ON stock_reservations(warehouse_id);
CREATE INDEX idx_stock_reservations_status ON stock_reservations(status);
