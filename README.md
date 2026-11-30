# StockFlow Microservices

StockFlow is an inventory and supply-chain application built with Spring Boot, React, MySQL 8, and Kafka.

## Run the complete local stack

Requirements: Docker Engine with the Compose plugin, at least 8 GB of available memory, and free ports 3000, 3306, 8080, 8761, 8888, and 9092.

```bash
cp .env.example .env
docker compose up --build
```

The first startup builds the frontend and eleven Spring Boot containers, initializes the eight MySQL databases, starts Kafka in local KRaft mode, applies each service's Flyway migrations, and then exposes the application.

- Frontend: <http://localhost:3000>
- API Gateway: <http://localhost:8080>
- Eureka dashboard: <http://localhost:8761>
- Config Server: <http://localhost:8888>
- MySQL: `localhost:3306`
- Kafka: `localhost:9092`

Keep the Compose process running in that terminal. To stop containers while keeping database data, press `Ctrl+C` and run `docker compose down`. The MySQL volume persists across restarts.

To follow service startup or inspect a single service:

```bash
docker compose ps
docker compose logs -f auth-service product-service inventory-service
```

To rebuild after changing a service:

```bash
docker compose up --build -d product-service
```

The database initialization script runs only when Compose creates a new `mysql-data` volume. To discard local database contents and initialize from scratch, run `docker compose down --volumes` and then `docker compose up --build`. The volume removal permanently deletes the data in that local Compose database.

The default passwords in `.env.example` are for local development only. Change them before exposing the stack outside your machine. Auth generates an ephemeral signing key when no JWT key pair is configured; tokens become invalid if the Auth container is recreated.

## Database design

Each of the eight domain services owns its own MySQL database and Flyway migrations. See [Database Design](docs/database/database-design.md) for table responsibilities, relationships, and initialization details.

## Run frontend checks

```bash
cd frontend
npm ci
npm run lint
npm run build
```

Individual Spring services can also be built and verified from their directories with `./mvnw verify`. The full local stack is described in [deployment/azure/README.md](deployment/azure/README.md) for the Azure deployment path.
