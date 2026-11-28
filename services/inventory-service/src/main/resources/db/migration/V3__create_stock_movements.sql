CREATE TABLE stock_movements (
    id BINARY(16) PRIMARY KEY,
    product_id BINARY(16) NOT NULL,
    warehouse_id BINARY(16) NOT NULL,
    type VARCHAR(32) NOT NULL,
    quantity_delta BIGINT NOT NULL,
    reserved_quantity_delta BIGINT NOT NULL,
    reference_id VARCHAR(100),
    reason VARCHAR(500),
    occurred_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_stock_movements_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT
);

CREATE INDEX idx_stock_movements_product_id ON stock_movements(product_id);
CREATE INDEX idx_stock_movements_warehouse_id ON stock_movements(warehouse_id);
CREATE INDEX idx_stock_movements_occurred_at ON stock_movements(occurred_at);
