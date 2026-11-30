CREATE TABLE invoices (
    id BINARY(16) PRIMARY KEY,
    sales_order_id BINARY(16) NOT NULL UNIQUE,
    total DECIMAL(38,2) NOT NULL CHECK (total >= 0),
    issued_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_invoices_sales_order FOREIGN KEY (sales_order_id) REFERENCES sales_orders(id)
);

CREATE TABLE payments (
    id BINARY(16) PRIMARY KEY,
    invoice_id BINARY(16) NOT NULL,
    amount DECIMAL(19,2) NOT NULL CHECK (amount > 0),
    method VARCHAR(32) NOT NULL,
    reference VARCHAR(100),
    paid_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id)
);

CREATE INDEX idx_payments_invoice ON payments(invoice_id);
