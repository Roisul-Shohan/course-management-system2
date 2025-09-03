@echo off
echo ======================================================
echo    Starting Course Management System with Real Email
echo ======================================================
echo.

REM Check if email server is configured
if not exist "email-backend.js" (
    echo Email server configuration not found.
    echo Please run setup-real-email.bat first to configure your Gmail credentials.
    pause
    exit /b 1
)

REM Check if Gmail credentials are configured
findstr /C:"coursemanagement101@gmail.com" email-backend.js >nul
if %ERRORLEVEL% EQU 0 (
    echo Gmail credentials are not configured yet.
    echo Running setup-real-email.bat to configure email...
    call setup-real-email.bat
    if %ERRORLEVEL% NEQ 0 (
        echo Email setup failed. Please configure manually.
        pause
        exit /b 1
    )
)

echo Starting Email Server (Real Email)...
start "Email Server" cmd /c node email-backend.js

echo.
echo Starting Main Application Server...
start "Main Server" cmd /c run-tomcat.bat

echo.
echo All servers started successfully!
echo.
echo Main application: http://localhost:8080
echo Email server: http://localhost:3001
echo.
echo Press any key to stop all servers...
pause

echo Stopping servers...
taskkill /f /im node.exe 2>nul
taskkill /f /im java.exe 2>nul

echo All servers stopped.
pause