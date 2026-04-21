#!/bin/bash
# Quick Start Script for LDU System - macOS/Linux

echo ""
echo "========================================"
echo "LDU Temporary System - Quick Start"
echo "========================================"
echo ""

echo "Step 1: Ensure MongoDB is running"
echo "  If not running, start it with: brew services start mongodb-community"
echo ""

echo "Step 2: Installing Backend Dependencies..."
cd backend
pip install -r requirements.txt
if [ $? -ne 0 ]; then
    echo "Failed to install backend dependencies"
    exit 1
fi
echo "Backend dependencies installed successfully!"
echo ""

cd ..
echo "Step 3: Installing Frontend Dependencies..."
cd frontend
npm install
if [ $? -ne 0 ]; then
    echo "Failed to install frontend dependencies"
    exit 1
fi
echo "Frontend dependencies installed successfully!"
echo ""

cd ..
echo ""
echo "========================================"
echo "Setup Complete!"
echo "========================================"
echo ""
echo "To start the application, run these commands in separate terminals:"
echo ""
echo "Terminal 1 - Backend:"
echo "  cd backend"
echo "  python -m uvicorn server:app --reload"
echo ""
echo "Terminal 2 - Frontend:"
echo "  cd frontend"
echo "  npm start"
echo ""
echo "Backend will be at: http://localhost:8000"
echo "Frontend will be at: http://localhost:3000"
echo ""
echo "Default Credentials:"
echo "  Admin: admin@example.com / admin123"
echo "  Supervisor: supervisor@example.com / super123"
echo "  User: user@example.com / user123"
echo ""
