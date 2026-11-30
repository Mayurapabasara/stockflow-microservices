# Database Design

StockFlow uses MySQL 8 with database-per-service ownership. Each service runs its own Flyway migrations at startup; there are no cross-service foreign keys. Services exchange IDs and business events through HTTP and Kafka rather than joining tables owned by another service.

## Database ownership

| Database | Owning service | Main data |
| --- | --- | --- |
| `auth_db` | Auth Service | Users, roles, user-role assignments, refresh-token hashes |
| `product_db` | Product Service | Products, categories, brands |
| `inventory_db` | Inventory Service | Warehouses, stock balances, movements, reservations |
| `supplier_db` | Supplier Service | Suppliers and supplier-product terms |
| `purchase_db` | Purchase Service | Purchase orders, order lines, goods receipts |
| `sales_db` | Sales Service | Customers, sales orders, invoices, payments |
| `notification_db` | Notification Service | Notification delivery records and retry state |
| `report_db` | Reporting Service | Event-fed sales/purchase summaries and inventory snapshots |

## Relationships and boundaries

```mermaid
erDiagram
  USERS ||--o{ USER_ROLES : assigned
  ROLES ||--o{ USER_ROLES : grants
  USERS ||--o{ REFRESH_TOKENS : owns

  CATEGORIES ||--o{ PRODUCTS : classifies
  BRANDS ||--o{ PRODUCTS : identifies

  WAREHOUSES ||--o{ INVENTORY : stores
  WAREHOUSES ||--o{ STOCK_MOVEMENTS : records
  WAREHOUSES ||--o{ STOCK_RESERVATIONS : reserves

  SUPPLIERS ||--o{ SUPPLIER_PRODUCTS : offers
  PURCHASE_ORDERS ||--|{ PURCHASE_ORDER_ITEMS : contains
  PURCHASE_ORDERS ||--o{ GOODS_RECEIPTS : received_as
  GOODS_RECEIPTS ||--|{ GOODS_RECEIPT_ITEMS : contains

  CUSTOMERS ||--o{ SALES_ORDERS : places
  SALES_ORDERS ||--|{ SALES_ORDER_ITEMS : contains
  SALES_ORDERS ||--o| INVOICES : billed_by
  INVOICES ||--o{ PAYMENTS : paid_by

  SALES_ORDERS }o..o{ SALES_SUMMARIES : event_projection
  GOODS_RECEIPTS }o..o{ PURCHASE_SUMMARIES : event_projection
  INVENTORY }o..o{ INVENTORY_SNAPSHOTS : event_projection
```

The solid relationships above are enforced inside their owning database. Dashed reporting relationships are logical event projections only: reporting rows are populated from Kafka and do not have foreign keys to transactional databases. Product, warehouse, and supplier IDs in other service databases are references validated through service APIs or workflow events.

## MySQL representation

- UUID identifiers use `BINARY(16)` for compact primary and foreign keys. Java uses `java.util.UUID`; Hibernate handles the database representation.
- Quantities and optimistic-lock versions use `BIGINT`.
- Monetary values use fixed-precision `DECIMAL`, never floating-point types.
- Timestamps use `DATETIME(6)` with application/JDBC timezone set to UTC.
- Flyway owns schema changes. Hibernate uses `ddl-auto: validate`, so it checks the mapped schema without creating or altering tables.
- Foreign keys and unique constraints remain local to each service database. Cross-service IDs intentionally have no database-level FK.

## Initialization and migrations

For local development, [deployment/docker/mysql/init-databases.sql](../../deployment/docker/mysql/init-databases.sql) creates the eight empty databases. Each service applies its migrations from `src/main/resources/db/migration` on startup. Database creation does not create application tables; Flyway does that when the corresponding service starts.

Existing databases are not dropped by the startup stack. For fresh schema changes, add a new numbered Flyway migration; do not edit an already-applied migration in an environment that contains data.

## Local connection defaults

The Compose stack configures each service with a database-specific JDBC URL against the internal `mysql` hostname and uses the local `stockflow` account (`stockflow` / `stockflow`). Direct service runs default to local MySQL as `root` / `root`. Change the Compose defaults in the root `.env` before using this setup outside a disposable local environment. Kubernetes and Azure use separately supplied credentials and TLS.

