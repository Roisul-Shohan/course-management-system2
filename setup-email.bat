@echo off
echo Setting up Course Management System with Gmail Integration...
echo.

REM Install Node.js dependencies
echo Installing Node.js dependencies...
npm install

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: npm install failed. Please ensure Node.js is installed.
    echo Download Node.js from: https://nodejs.org/
    pause
    exit /b 1
)

echo.
echo ========================================
echo IMPORTANT: Gmail Configuration Required
echo ========================================
echo.
echo Before running the server, you need to:
echo 1. Open email-server.js
echo 2. Replace 'your-email@gmail.com' with your Gmail address
echo 3. Replace 'your-app-password' with your Gmail App Password
echo.
echo To get Gmail App Password:
echo 1. Enable 2-Factor Authentication on Gmail
echo 2. Go to Google Account ^> Security ^> App passwords
echo 3. Generate password for 'Mail'
echo 4. Use that password (not your regular Gmail password)
echo.
echo After configuration, run: npm start
echo.
pause
