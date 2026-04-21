@echo off
REM Quick Start Script for LDU System - Windows

echo.
echo ========================================
echo LDU Temporary System - Quick Start
echo ========================================
echo.

echo Step 1: Starting MongoDB (make sure it's installed)
echo If MongoDB is not running, start it manually:
echo   - Windows: mongod
echo   - Or use Docker: docker run -d -p 27017:27017 mongo
echo.

echo Step 2: Installing Backend Dependencies...
cd backend
call pip install -r requirements.txt
if errorlevel 1 (
    echo Failed to install backend dependencies
    pause
    exit /b 1
)
echo Backend dependencies installed successfully!
echo.

cd ..
echo Step 3: Installing Frontend Dependencies...
cd frontend
call npm install
if errorlevel 1 (
    echo Failed to install frontend dependencies
    pause
    exit /b 1
)
echo Frontend dependencies installed successfully!
echo.

cd ..
echo.
echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo To start the application, run these commands in separate terminals:
echo.
echo Terminal 1 - Backend:
echo   cd backend
echo   python -m uvicorn server:app --reload
echo.
echo Terminal 2 - Frontend:
echo   cd frontend
echo   npm start
echo.
echo Backend will be at: http://localhost:8000
echo Frontend will be at: http://localhost:3000
echo.
echo Default Credentials:
echo   Admin: admin@example.com / admin123
echo   Supervisor: supervisor@example.com / super123
echo   User: user@example.com / user123
echo.
pause
