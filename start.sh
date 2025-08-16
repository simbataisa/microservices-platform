#!/bin/bash

# Quick start script for Spring Microservices Platform

echo "🚀 Starting Spring Microservices Platform..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Check if Docker and Docker Compose are installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker and try again."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker Compose and try again."
    exit 1
fi

# Parse command line arguments
BUILD_IMAGES=false
DETACHED=true

while [[ $# -gt 0 ]]; do
    case $1 in
        --build)
            BUILD_IMAGES=true
            shift
            ;;
        --foreground)
            DETACHED=false
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --build         Build Docker images before starting"
            echo "  --foreground    Run in foreground (don't detach)"
            echo "  -h, --help      Show this help message"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Build images if requested
if [ "$BUILD_IMAGES" = true ]; then
    print_step "Building Docker images..."
    if ./build.sh --docker; then
        print_status "✅ Docker images built successfully!"
    else
        print_error "❌ Failed to build Docker images!"
        exit 1
    fi
fi

# Start services with Docker Compose
print_step "Starting services with Docker Compose..."

COMPOSE_CMD="docker-compose up"
if [ "$DETACHED" = true ]; then
    COMPOSE_CMD="$COMPOSE_CMD -d"
fi

if $COMPOSE_CMD; then
    print_status "✅ Services started successfully!"
    
    if [ "$DETACHED" = true ]; then
        echo ""
        print_status "🌐 Service URLs:"
        print_status "  • Eureka Dashboard: http://localhost:8761"
        print_status "  • API Gateway: http://localhost:8080"
        print_status "  • Auth Service: http://localhost:8081"
        print_status "  • User Service: http://localhost:8082"
        print_status "  • Order Service: http://localhost:8083"
        print_status "  • Notification Service: http://localhost:8084"
        print_status "  • Config Server: http://localhost:8888"
        echo ""
        print_status "📊 Health Checks:"
        print_status "  • Gateway Health: http://localhost:8080/actuator/health"
        print_status "  • Auth Health: http://localhost:8081/actuator/health"
        print_status "  • User Health: http://localhost:8082/actuator/health"
        print_status "  • Order Health: http://localhost:8083/actuator/health"
        print_status "  • Notification Health: http://localhost:8084/actuator/health"
        echo ""
        print_status "🔐 Default Credentials:"
        print_status "  • Username: admin / Password: password (ROLE_ADMIN)"
        print_status "  • Username: user / Password: password (ROLE_USER)"
        echo ""
        print_status "📝 Useful Commands:"
        print_status "  • View logs: docker-compose logs -f [service-name]"
        print_status "  • Stop services: docker-compose down"
        print_status "  • Restart service: docker-compose restart [service-name]"
        echo ""
        print_warning "⏳ Services may take a few minutes to fully start up."
        print_warning "   Check the health endpoints to verify all services are ready."
    fi
else
    print_error "❌ Failed to start services!"
    exit 1
fi