CREATE TABLE notifications (
    id BINARY(16) PRIMARY KEY,
    event_key VARCHAR(200) NOT NULL UNIQUE,
    type VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL,
    recipient VARCHAR(254) NOT NULL,
    subject VARCHAR(200) NOT NULL,
    details VARCHAR(2000) NOT NULL,
    attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
    created_at DATETIME(6) NOT NULL,
    sent_at DATETIME(6)
);

CREATE INDEX idx_notifications_pending ON notifications(status, created_at);
