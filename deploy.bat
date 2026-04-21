@echo off
REM LDU System - Production Deployment Script for Windows

echo =========================================
echo LDU System - Production Deployment Script
echo =========================================
echo.

REM Configuration
set DEPLOYMENT_DIR=%CD%
set BACKEND_DIR=%DEPLOYMENT_DIR%\backend
set FRONTEND_DIR=%DEPLOYMENT_DIR%\frontend
set LOG_DIR=%DEPLOYMENT_DIR%\logs

REM Create logs directory
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

echo [INFO] Checking prerequisites...

REM Check Node.js
where node >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Node.js is not installed
    exit /b 1
)

REM Check Python
where python >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Python is not installed
    exit /b 1
)

echo [INFO] Node version: 
node --version
echo [INFO] Python version: 
python --version

REM Stop existing processes
echo [INFO] Stopping existing processes...
pm2 stop all 2>nul
pm2 delete all 2>nul

REM Install backend dependencies
echo [INFO] Installing backend dependencies...
cd /d "%BACKEND_DIR%"
pip install -r requirements.txt
if errorlevel 1 (
    echo [ERROR] Failed to install backend dependencies
    exit /b 1
)
echo [INFO] Backend dependencies installed

REM Install frontend dependencies
echo [INFO] Installing frontend dependencies...
cd /d "%FRONTEND_DIR%"
call npm install
if errorlevel 1 (
    echo [ERROR] Failed to install frontend dependencies
    exit /b 1
)
echo [INFO] Frontend dependencies installed

REM Build frontend
echo [INFO] Building frontend for production...
call npm run build
if errorlevel 1 (
    echo [ERROR] Failed to build frontend
    exit /b 1
)
echo [INFO] Frontend build completed

REM Check environment files
echo [INFO] Checking environment configuration...
if not exist "%BACKEND_DIR%\.env.production" (
    echo [ERROR] Backend .env.production file not found!
    exit /b 1
)

if not exist "%FRONTEND_DIR%\.env.production" (
    echo [ERROR] Frontend .env.production file not found!
    exit /b 1
)
echo [INFO] Environment files configured

REM Start with PM2
echo [INFO] Starting applications with PM2...
cd /d "%DEPLOYMENT_DIR%"

REM Check if PM2 is installed
where pm2 >nul 2>nul
if errorlevel 1 (
    echo [INFO] Installing PM2 globally...
    call npm install -g pm2
)

REM Start applications
pm2 start ecosystem.config.js --env production
if errorlevel 1 (
    echo [ERROR] Failed to start applications
    exit /b 1
)

pm2 save
pm2 startup

echo.
echo [INFO] Deployment completed!
echo.
echo Application Status:
pm2 status

echo.
echo =========================================
echo Logs Location:
echo   Frontend: %LOG_DIR%\frontend-out.log
echo   Backend:  %LOG_DIR%\backend-out.log
echo.
echo Check logs with:
echo   pm2 logs
echo.
echo Access your application at:
echo   Frontend: http://localhost:3000
echo   Backend:  http://localhost:8000
echo =========================================
echo.
pause
