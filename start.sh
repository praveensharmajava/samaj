#!/bin/bash

# HumHub Professional Networking Platform - Quick Start Script
# This script helps you get started with your professional networking platform

set -e

echo "🏢 HumHub Professional Networking Platform Setup"
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        echo "Visit: https://docs.docker.com/get-docker/"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        echo "Visit: https://docs.docker.com/compose/install/"
        exit 1
    fi
    
    print_status "Docker and Docker Compose are installed"
}

# Check if .env file exists
check_env_file() {
    if [ ! -f .env ]; then
        print_warning ".env file not found. Creating from template..."
        if [ -f env.example ]; then
            cp env.example .env
            print_status ".env file created from template"
            print_warning "Please edit .env file with your configuration before continuing"
            echo ""
            echo "Key settings to update in .env:"
            echo "- MYSQL_PASSWORD"
            echo "- HUMHUB_ADMIN_EMAIL"
            echo "- HUMHUB_ADMIN_PASSWORD"
            echo "- COMPANY_NAME"
            echo "- COMPANY_DOMAIN"
            echo ""
            read -p "Press Enter after updating .env file to continue..."
        else
            print_error "env.example file not found. Cannot create .env file."
            exit 1
        fi
    else
        print_status ".env file exists"
    fi
}

# Create necessary directories
create_directories() {
    print_info "Creating necessary directories..."
    
    directories=(
        "humhub_config"
        "humhub_uploads"
        "humhub_modules"
        "humhub_themes"
        "nginx/logs"
        "nginx/ssl"
    )
    
    for dir in "${directories[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            print_status "Created directory: $dir"
        fi
    done
}

# Generate SSL certificates for development
generate_ssl_certs() {
    if [ ! -f nginx/ssl/cert.pem ] || [ ! -f nginx/ssl/private.key ]; then
        print_info "Generating self-signed SSL certificates for development..."
        
        openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
            -keyout nginx/ssl/private.key \
            -out nginx/ssl/cert.pem \
            -subj "/C=US/ST=State/L=City/O=Organization/CN=localhost" \
            2>/dev/null || {
                print_warning "OpenSSL not found. SSL certificates not generated."
                print_info "You can generate them later or use HTTP only for development."
            }
        
        if [ -f nginx/ssl/cert.pem ]; then
            print_status "SSL certificates generated"
        fi
    else
        print_status "SSL certificates already exist"
    fi
}

# Start the services
start_services() {
    print_info "Starting HumHub Professional Networking Platform..."
    
    # Pull latest images
    print_info "Pulling Docker images..."
    docker-compose pull
    
    # Start services
    print_info "Starting services..."
    docker-compose up -d
    
    print_status "Services started successfully!"
}

# Wait for services to be ready
wait_for_services() {
    print_info "Waiting for services to be ready..."
    
    # Wait for MySQL
    print_info "Waiting for database..."
    timeout=60
    while ! docker-compose exec -T db mysqladmin ping -h"localhost" --silent &> /dev/null; do
        timeout=$((timeout - 1))
        if [ $timeout -eq 0 ]; then
            print_error "Database failed to start within 60 seconds"
            exit 1
        fi
        sleep 1
    done
    print_status "Database is ready"
    
    # Wait for HumHub
    print_info "Waiting for HumHub application..."
    timeout=60
    while ! curl -s http://localhost:8080 > /dev/null; do
        timeout=$((timeout - 1))
        if [ $timeout -eq 0 ]; then
            print_error "HumHub failed to start within 60 seconds"
            exit 1
        fi
        sleep 1
    done
    print_status "HumHub is ready"
}

# Display access information
show_access_info() {
    echo ""
    echo "🎉 HumHub Professional Networking Platform is ready!"
    echo "=================================================="
    echo ""
    echo "📱 Access your platform:"
    echo "   Web Interface: http://localhost:8080"
    echo "   Admin Panel:   http://localhost:8080/admin"
    echo ""
    echo "🛠️  Development tools:"
    echo "   Email Testing: http://localhost:8025 (MailHog)"
    echo "   Database:      localhost:3306"
    echo "   Redis:         localhost:6379"
    echo ""
    echo "📋 Next steps:"
    echo "   1. Open http://localhost:8080 in your browser"
    echo "   2. Complete the HumHub installation wizard"
    echo "   3. Install professional modules from the marketplace"
    echo "   4. Configure professional profile fields"
    echo "   5. Create professional spaces and content"
    echo ""
    echo "📚 Documentation:"
    echo "   Setup Guide:        ./SETUP_GUIDE.md"
    echo "   Customization:      ./PROFESSIONAL_CUSTOMIZATION.md"
    echo "   HumHub Docs:        https://docs.humhub.org/"
    echo ""
    echo "🆘 Troubleshooting:"
    echo "   View logs:          docker-compose logs"
    echo "   Restart services:   docker-compose restart"
    echo "   Stop services:      docker-compose down"
    echo ""
}

# Show service status
show_status() {
    echo "📊 Service Status:"
    echo "=================="
    docker-compose ps
    echo ""
}

# Main execution
main() {
    echo ""
    print_info "Starting setup process..."
    echo ""
    
    check_docker
    check_env_file
    create_directories
    generate_ssl_certs
    start_services
    wait_for_services
    show_status
    show_access_info
}

# Handle script arguments
case "${1:-}" in
    "start")
        print_info "Starting services..."
        docker-compose up -d
        wait_for_services
        show_access_info
        ;;
    "stop")
        print_info "Stopping services..."
        docker-compose down
        print_status "Services stopped"
        ;;
    "restart")
        print_info "Restarting services..."
        docker-compose restart
        wait_for_services
        print_status "Services restarted"
        ;;
    "status")
        show_status
        ;;
    "logs")
        docker-compose logs -f
        ;;
    "update")
        print_info "Updating services..."
        docker-compose pull
        docker-compose up -d
        print_status "Services updated"
        ;;
    "backup")
        print_info "Creating backup..."
        timestamp=$(date +%Y%m%d_%H%M%S)
        docker-compose exec -T db mysqldump -u root -p${MYSQL_ROOT_PASSWORD} humhub > "backup_${timestamp}.sql"
        print_status "Database backup created: backup_${timestamp}.sql"
        ;;
    "help"|"-h"|"--help")
        echo "HumHub Professional Networking Platform - Quick Start Script"
        echo ""
        echo "Usage: $0 [command]"
        echo ""
        echo "Commands:"
        echo "  (no command)  - Full setup and start"
        echo "  start         - Start services"
        echo "  stop          - Stop services"
        echo "  restart       - Restart services"
        echo "  status        - Show service status"
        echo "  logs          - Show service logs"
        echo "  update        - Update and restart services"
        echo "  backup        - Create database backup"
        echo "  help          - Show this help"
        echo ""
        ;;
    *)
        main
        ;;
esac
