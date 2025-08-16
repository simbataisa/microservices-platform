# Spring Microservices Platform

A comprehensive multi-module Maven Spring Boot microservices platform featuring:

## 🏗️ Architecture Components

- **Spring Cloud Gateway** - API Gateway for routing and load balancing
- **Spring Authorization Server** - OAuth2/JWT authentication and authorization
- **Spring Security** - Security framework integration
- **Spring JOOQ** - Type-safe SQL query builder
- **Spring Integration** - Enterprise integration patterns
- **Spring State Machine** - State management for business processes
- **Flyway** - Database migration management
- **PostgreSQL** - Primary database
- **Docker** - Containerization
- **Eureka** - Service discovery

## 📁 Project Structure

```
spring-microservices-platform/
├── common/                 # Shared utilities and DTOs
├── gateway-service/        # Spring Cloud Gateway (Port: 8080)
├── auth-service/          # Authorization Server (Port: 8081)
├── user-service/          # User Management (Port: 8082)
├── order-service/         # Order Management (Port: 8083)
├── notification-service/  # Notification System (Port: 8084)
├── config-server/         # Configuration Server (Port: 8888)
├── docker-compose.yml     # Docker orchestration
└── pom.xml               # Root Maven configuration
```

## 🚀 Quick Start

### Prerequisites

- Java 17+
- Maven 3.8+
- Docker & Docker Compose
- PostgreSQL (if running locally)

### 1. Build the Project

```bash
# Build all modules
mvn clean install

# Skip tests for faster build
mvn clean install -DskipTests
```

### 2. Start with Docker Compose

```bash
# Start all services with dependencies
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

### 3. Manual Setup (Development)

#### Start PostgreSQL
```bash
# Using Docker
docker run --name postgres-dev \
  -e POSTGRES_DB=postgres \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -p 5432:5432 \
  -d postgres:15-alpine

# Create databases
docker exec -it postgres-dev psql -U postgres -c "CREATE DATABASE auth_db;"
docker exec -it postgres-dev psql -U postgres -c "CREATE DATABASE user_db;"
docker exec -it postgres-dev psql -U postgres -c "CREATE DATABASE order_db;"
docker exec -it postgres-dev psql -U postgres -c "CREATE DATABASE notification_db;"
```

#### Start Eureka Server
```bash
# Download and run Eureka server or use Docker
docker run -p 8761:8761 steeltoeoss/eureka-server
```

#### Run Services in Order
```bash
# 1. Config Server
cd config-server && mvn spring-boot:run

# 2. Auth Service
cd auth-service && mvn spring-boot:run

# 3. User Service
cd user-service && mvn spring-boot:run

# 4. Order Service
cd order-service && mvn spring-boot:run

# 5. Notification Service
cd notification-service && mvn spring-boot:run

# 6. Gateway Service
cd gateway-service && mvn spring-boot:run
```

## 🔧 Configuration

### Database Migration

Each service uses Flyway for database migrations:

```bash
# Run migrations for a specific service
cd auth-service && mvn flyway:migrate
cd user-service && mvn flyway:migrate
cd order-service && mvn flyway:migrate
cd notification-service && mvn flyway:migrate
```

### JOOQ Code Generation

Generate type-safe database access code:

```bash
# Generate JOOQ classes for auth service
cd auth-service && mvn jooq-codegen:generate

# Generate JOOQ classes for user service
cd user-service && mvn jooq-codegen:generate

# Generate JOOQ classes for order service
cd order-service && mvn jooq-codegen:generate
```

## 🔐 Security & Authentication

### OAuth2 Flow

1. **Authorization Server** (auth-service:8081) issues JWT tokens
2. **Gateway** validates tokens and routes requests
3. **Resource servers** validate JWT tokens

### Default Credentials

- **Username**: `admin` / **Password**: `password` (ROLE_ADMIN)
- **Username**: `user` / **Password**: `password` (ROLE_USER)

### Client Configuration

- **Client ID**: `gateway-client`
- **Client Secret**: `secret`
- **Redirect URI**: `http://localhost:8080/login/oauth2/code/gateway-client`

## 📡 API Endpoints

### Gateway Routes (Port: 8080)

- `/api/auth/**` → Auth Service
- `/api/users/**` → User Service  
- `/api/orders/**` → Order Service
- `/api/notifications/**` → Notification Service

### Service Discovery

- **Eureka Dashboard**: http://localhost:8761
- **Gateway Actuator**: http://localhost:8080/actuator
- **Auth Service Actuator**: http://localhost:8081/actuator

## 🧪 Testing

### Unit Tests
```bash
mvn test
```

### Integration Tests with Testcontainers
```bash
mvn verify
```

### API Testing
```bash
# Get OAuth2 token
curl -X POST http://localhost:8081/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=gateway-client&client_secret=secret"

# Use token to access protected endpoints
curl -H "Authorization: Bearer <token>" http://localhost:8080/api/users
```

## 🐳 Docker

### Build Images
```bash
# Build all service images
mvn clean package
docker-compose build

# Build specific service
cd gateway-service && mvn clean package
docker build -t gateway-service:latest .
```

### Environment Variables

Key environment variables for Docker deployment:

- `SPRING_DATASOURCE_URL`
- `SPRING_DATASOURCE_USERNAME`
- `SPRING_DATASOURCE_PASSWORD`
- `EUREKA_CLIENT_SERVICE_URL_DEFAULTZONE`
- `SPRING_SECURITY_OAUTH2_RESOURCESERVER_JWT_JWK_SET_URI`

## 🔄 State Machine (User Service)

User lifecycle management with Spring State Machine:

- **PENDING** → **ACTIVE** (activate)
- **ACTIVE** → **SUSPENDED** (suspend)
- **ACTIVE** → **DEACTIVATED** (deactivate)
- **SUSPENDED** → **ACTIVE** (reactivate)
- **SUSPENDED** → **DEACTIVATED** (deactivate)

## 📨 Integration Patterns (Notification Service)

Spring Integration flows for:

- Email notifications
- Event processing
- Message routing
- System integration

## 🛠️ Development

### Adding New Services

1. Create new module directory
2. Add module to root `pom.xml`
3. Create service-specific `pom.xml`
4. Implement Spring Boot application
5. Add Docker configuration
6. Update `docker-compose.yml`

### Code Style

- Java 17 features
- Spring Boot 3.x conventions
- RESTful API design
- Comprehensive error handling
- Actuator health checks

## 📚 Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Framework | Spring Boot | 3.2.0 |
| Cloud | Spring Cloud | 2023.0.0 |
| Security | Spring Security | 6.x |
| Database | PostgreSQL | 15 |
| ORM | Spring Data JPA | 3.x |
| Query Builder | JOOQ | 3.18.7 |
| Migration | Flyway | 9.22.3 |
| Container | Docker | Latest |
| Build Tool | Maven | 3.8+ |
| Java | OpenJDK | 17 |

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## 📄 License

This project is licensed under the MIT License.