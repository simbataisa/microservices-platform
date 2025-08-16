#!/bin/bash

# Stop script for Spring Microservices Platform

echo "🛑 Stopping Spring Microservices Platform..."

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

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed."
    exit 1
fi

# Parse command line arguments
REMOVE_VOLUMES=false
REMOVE_IMAGES=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --volumes)
            REMOVE_VOLUMES=true
            shift
            ;;
        --images)
            REMOVE_IMAGES=true
            shift
            ;;
        --clean)
            REMOVE_VOLUMES=true
            REMOVE_IMAGES=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --volumes       Remove volumes (database data will be lost)"
            echo "  --images        Remove Docker images"
            echo "  --clean         Remove both volumes and images"
            echo "  -h, --help      Show this help message"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Stop services
print_step "Stopping Docker Compose services..."
if docker-compose down; then
    print_status "✅ Services stopped successfully!"
else
    print_error "❌ Failed to stop services!"
    exit 1
fi

# Remove volumes if requested
if [ "$REMOVE_VOLUMES" = true ]; then
    print_step "Removing volumes..."
    if docker-compose down -v; then
        print_status "✅ Volumes removed successfully!"
        print_warning "⚠️  Database data has been deleted!"
    else
        print_error "❌ Failed to remove volumes!"
    fi
fi

# Remove images if requested
if [ "$REMOVE_IMAGES" = true ]; then
    print_step "Removing Docker images..."
    
    images=("gateway-service:latest" "auth-service:latest" "user-service:latest" "order-service:latest" "notification-service:latest" "config-server:latest")
    
    for image in "${images[@]}"; do
        if docker image inspect "$image" &> /dev/null; then
            print_status "Removing image: $image"
            docker rmi "$image"
        else
            print_warning "Image not found: $image"
        fi
    done
    
    print_status "✅ Images cleanup completed!"
fi

print_status "🎉 Platform stopped successfully!"

# Show cleanup commands
echo ""
print_status "🧹 Additional cleanup commands:"
print_status "  • Remove all stopped containers: docker container prune"
print_status "  • Remove unused networks: docker network prune"
print_status "  • Remove unused volumes: docker volume prune"
print_status "  • Remove unused images: docker image prune"
print_status "  • Full cleanup: docker system prune -a"