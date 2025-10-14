@echo off
cls
echo ===============================================
echo    Course Management System - Startup Script
echo ===============================================
echo.

echo [INFO] This script will start all required services:
echo   1. MySQL Database Server
echo   2. Maven Tomcat Server (Java Web Application)
echo   3. Email Service (Java-based, integrated with web app)
echo.

echo [STEP 1/3] Starting MySQL Database...
echo ===============================================
echo Checking MySQL service status...
net start | findstr /i "mysql" >nul
if %errorlevel% == 0 (
    echo ✅ MySQL is already running
) else (
    echo Starting MySQL service...
    net start mysql80
    if %errorlevel% == 0 (
        echo ✅ MySQL started successfully
    ) else (
        echo ❌ Failed to start MySQL. Please start it manually from:
        echo    - Services.msc (look for MySQL80)
        echo    - Or MySQL Workbench
        echo    - Or command: net start mysql80
        pause
        exit /b 1
    )
)
echo.

echo [STEP 2/3] Compiling and Starting Java Web Application...
echo ===============================================
echo Cleaning and compiling project...
mvn clean compile
if %errorlevel% neq 0 (
    echo ❌ Compilation failed. Please check the errors above.
    pause
    exit /b 1
)
echo ✅ Compilation successful
echo.

echo Starting Tomcat server...
echo ===============================================
echo [INFO] The web application will be available at: http://localhost:8080
echo [INFO] Admin login - Username: admin, Password: admin123
echo [INFO] Press Ctrl+C to stop the server when done
echo.
echo Starting server in 3 seconds...
timeout /t 3 /nobreak >nul

mvn tomcat7:run

echo.
echo ===============================================
echo       Course Management System - Stopped
echo ===============================================
pause
