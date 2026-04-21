#!/bin/bash
# LDU System - Production Deployment Script
# Run this script to deploy the application to production

set -e  # Exit on error

echo "========================================="
echo "LDU System - Production Deployment Script"
echo "========================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
DEPLOYMENT_DIR="${DEPLOYMENT_DIR:-.}"
BACKEND_DIR="$DEPLOYMENT_DIR/backend"
FRONTEND_DIR="$DEPLOYMENT_DIR/frontend"
LOG_DIR="$DEPLOYMENT_DIR/logs"

# Create logs directory
mkdir -p "$LOG_DIR"

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Step 1: Check prerequisites
log_info "Checking prerequisites..."

if ! command -v node &> /dev/null; then
    log_error "Node.js is not installed"
    exit 1
fi

if ! command -v python3 &> /dev/null; then
    log_error "Python 3 is not installed"
    exit 1
fi

if ! command -v mongod &> /dev/null && ! command -v mongo &> /dev/null; then
    log_warn "MongoDB is not in PATH. Make sure MongoDB is running!"
fi

log_info "Node version: $(node --version)"
log_info "Python version: $(python3 --version)"

# Step 2: Stop existing processes
log_info "Stopping existing processes..."
pm2 stop all 2>/dev/null || true
pm2 delete all 2>/dev/null || true

# Step 3: Install backend dependencies
log_info "Installing backend dependencies..."
cd "$BACKEND_DIR"
pip3 install -r requirements.txt --quiet || {
    log_error "Failed to install backend dependencies"
    exit 1
}
log_info "Backend dependencies installed"

# Step 4: Install frontend dependencies
log_info "Installing frontend dependencies..."
cd "$FRONTEND_DIR"
npm install --silent || {
    log_error "Failed to install frontend dependencies"
    exit 1
}
log_info "Frontend dependencies installed"

# Step 5: Build frontend
log_info "Building frontend for production..."
npm run build --silent || {
    log_error "Failed to build frontend"
    exit 1
}
log_info "Frontend build completed"

# Step 6: Check environment files
log_info "Checking environment configuration..."
if [ ! -f "$BACKEND_DIR/.env.production" ]; then
    log_error "Backend .env.production file not found!"
    log_info "Create it from .env.production.example"
    exit 1
fi

if [ ! -f "$FRONTEND_DIR/.env.production" ]; then
    log_error "Frontend .env.production file not found!"
    log_info "Create it from .env.production.example"
    exit 1
fi
log_info "Environment files configured"

# Step 7: Start with PM2
log_info "Starting applications with PM2..."
cd "$DEPLOYMENT_DIR"

# Install PM2 globally if not present
if ! command -v pm2 &> /dev/null; then
    log_info "Installing PM2..."
    npm install -g pm2 --silent
fi

# Start with ecosystem config
pm2 start ecosystem.config.js --env production || {
    log_error "Failed to start applications"
    exit 1
}

# Save PM2 config
pm2 save
pm2 startup

log_info "Applications started successfully!"

# Step 8: Display status
echo ""
log_info "Deployment completed!"
echo ""
echo "Application Status:"
pm2 status

echo ""
echo "========================================="
echo "Logs Location:"
echo "  Frontend: $LOG_DIR/frontend-out.log"
echo "  Backend:  $LOG_DIR/backend-out.log"
echo ""
echo "Check logs with:"
echo "  pm2 logs"
echo ""
echo "Access your application at:"
echo "  Frontend: http://localhost:3000"
echo "  Backend:  http://localhost:8000"
echo "========================================="
