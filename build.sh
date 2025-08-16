#!/bin/bash

# Build script for Spring Microservices Platform

echo "🏗️  Building Spring Microservices Platform..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    print_error "Maven is not installed. Please install Maven 3.8+ and try again."
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_warning "Docker is not installed. You won't be able to build Docker images."
fi

# Check Java version
JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d'.' -f1)
if [ "$JAVA_VERSION" -lt 17 ]; then
    print_error "Java 17 or higher is required. Current version: $JAVA_VERSION"
    exit 1
fi

print_status "Java version check passed: $JAVA_VERSION"

# Parse command line arguments
SKIP_TESTS=false
BUILD_DOCKER=false
CLEAN_BUILD=true

while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        --docker)
            BUILD_DOCKER=true
            shift
            ;;
        --no-clean)
            CLEAN_BUILD=false
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --skip-tests    Skip running tests"
            echo "  --docker        Build Docker images"
            echo "  --no-clean      Skip clean phase"
            echo "  -h, --help      Show this help message"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Build command
BUILD_CMD="mvn"
if [ "$CLEAN_BUILD" = true ]; then
    BUILD_CMD="$BUILD_CMD clean"
fi
BUILD_CMD="$BUILD_CMD install"

BUILD_CMD="$BUILD_CMD -Djooq.codegen.skip=true"

if [ "$SKIP_TESTS" = true ]; then
    BUILD_CMD="$BUILD_CMD -DskipTests"
    print_warning "Skipping tests as requested"
fi

# Execute build
print_status "Executing: $BUILD_CMD"
if $BUILD_CMD; then
    print_status "✅ Maven build completed successfully!"
else
    print_error "❌ Maven build failed!"
    exit 1
fi

# Build Docker images if requested
if [ "$BUILD_DOCKER" = true ]; then
    if command -v docker &> /dev/null; then
        print_status "Building Docker images..."
        
        services=("gateway-service" "auth-service" "user-service" "order-service" "notification-service" "config-server")
        
        for service in "${services[@]}"; do
            if [ -d "$service" ]; then
                print_status "Building Docker image for $service..."
                cd "$service"
                if docker build -t "$service:latest" .; then
                    print_status "✅ Docker image for $service built successfully!"
                else
                    print_error "❌ Failed to build Docker image for $service"
                fi
                cd ..
            else
                print_warning "Directory $service not found, skipping..."
            fi
        done
    else
        print_error "Docker is not available. Cannot build Docker images."
        exit 1
    fi
fi

print_status "🎉 Build process completed!"
print_status ""
print_status "Next steps:"
print_status "1. Start PostgreSQL: docker run --name postgres-dev -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15-alpine"
print_status "2. Start Eureka: docker run -p 8761:8761 steeltoeoss/eureka-server"
print_status "3. Run services: cd <service-name> && mvn spring-boot:run"
print_status "4. Or use Docker Compose: docker-compose up -d"