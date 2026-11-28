CREATE TABLE goods_receipts (
    id BINARY(16) PRIMARY KEY,
    purchase_order_id BINARY(16) NOT NULL,
    received_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_goods_receipts_order FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(id)
);

CREATE TABLE goods_receipt_items (
    id BINARY(16) PRIMARY KEY,
    goods_receipt_id BINARY(16) NOT NULL,
    purchase_order_item_id BINARY(16) NOT NULL,
    quantity BIGINT NOT NULL CHECK (quantity > 0),
    CONSTRAINT uk_goods_receipt_order_item UNIQUE (goods_receipt_id, purchase_order_item_id),
    CONSTRAINT fk_receipt_items_receipt FOREIGN KEY (goods_receipt_id) REFERENCES goods_receipts(id),
    CONSTRAINT fk_receipt_items_order_item FOREIGN KEY (purchase_order_item_id) REFERENCES purchase_order_items(id)
);

CREATE INDEX idx_goods_receipts_order ON goods_receipts(purchase_order_id);
CREATE INDEX idx_goods_receipt_items_order_item ON goods_receipt_items(purchase_order_item_id);
