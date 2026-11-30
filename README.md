# StockFlow

StockFlow is an inventory and supply-chain management platform built as a Maven/React monorepo. The system uses Spring Boot microservices, MySQL 8, Kafka, Spring Cloud Gateway, and Eureka service discovery.

## Architecture

```text
React frontend ──HTTP──> API Gateway ──> Eureka-registered services
                                      ├── Auth
                                      ├── Product
                                      ├── Inventory
                                      ├── Supplier
                                      ├── Purchase
                                      ├── Sales
                                      ├── Notification
                                      └── Reporting

Services ──events──> Kafka
Each domain service ──> its own MySQL database
```

The eight domain services own separate databases. Flyway applies each service's schema migrations during startup. Kafka carries product, inventory, purchase, sales, and reporting events between services.

## Run the complete local stack

Requirements: Docker Engine with the Compose plugin, at least 8 GB of available memory, and free ports 3000, 3306, 8080, 8761, 8888, and 9092.

```bash
cp .env.example .env
docker compose up --build
```

On first startup, Compose builds the frontend and eleven Spring Boot containers, initializes the eight MySQL databases, starts Kafka in local KRaft mode, and applies Flyway migrations.

- Frontend: <http://localhost:3000>
- API Gateway: <http://localhost:8080>
- Eureka dashboard: <http://localhost:8761>
- Config Server: <http://localhost:8888>
- MySQL: `localhost:3306`
- Kafka: `localhost:9092`

Keep Compose running while using StockFlow. To stop containers while keeping database contents, press `Ctrl+C` and run `docker compose down`. The MySQL volume persists across restarts.

Inspect service status and logs with:

```bash
docker compose ps
docker compose logs -f auth-service product-service inventory-service
```

Rebuild a service after changing its source with `docker compose up --build -d product-service` (replace the service name as needed).

The database initialization script runs only when Compose creates a new `mysql-data` volume. To discard local database contents and initialize from scratch, run `docker compose down --volumes`, then `docker compose up --build`. Removing the volume permanently deletes that local database data.

The example passwords in `.env.example` are for local development only. Change them before exposing the stack outside your machine. If no JWT key pair is configured, Auth generates an ephemeral signing key; tokens become invalid if its container is recreated.

## Local development without Compose-built services

You can start the backing dependencies with `docker compose up -d mysql kafka`, then run an individual Spring service from its directory with `./mvnw spring-boot:run`. Start discovery and the API Gateway as well when service discovery and frontend API calls are needed. Run the frontend separately with `cd frontend && npm ci && npm run dev`; Vite serves it at <http://localhost:5173>.

## Database design

See [Database Design](docs/database/database-design.md) for database ownership, table relationships, MySQL types, and Flyway initialization details.

## Build and verify

```bash
./mvnw verify
cd frontend
npm ci
npm run lint
npm run build
```

Individual service READMEs contain service-specific configuration. Azure deployment resources and instructions are under [deployment/azure](deployment/azure/README.md).
