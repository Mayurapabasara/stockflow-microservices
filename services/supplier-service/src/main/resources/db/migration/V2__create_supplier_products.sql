CREATE TABLE supplier_products (
    id BINARY(16) PRIMARY KEY,
    supplier_id BINARY(16) NOT NULL,
    product_id BINARY(16) NOT NULL,
    supplier_sku VARCHAR(64),
    unit_price DECIMAL(19, 2) NOT NULL CHECK (unit_price >= 0),
    lead_time_days INTEGER NOT NULL CHECK (lead_time_days >= 0),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    CONSTRAINT uk_supplier_products_supplier_product UNIQUE (supplier_id, product_id),
    CONSTRAINT fk_supplier_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE
);

CREATE INDEX idx_supplier_products_supplier_id ON supplier_products(supplier_id);
CREATE INDEX idx_supplier_products_product_id ON supplier_products(product_id);
