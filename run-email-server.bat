@echo off
echo Starting Email Server...
echo.
echo Installing dependencies...
call npm install
echo.
echo Starting Node.js email server on port 3001...
echo Email server will send verification emails via Gmail SMTP
echo.
node email-backend.js
pause
