@echo off
echo Quick Start - Course Management System
echo.

REM Kill any existing servers
taskkill /f /im node.exe 2>nul
taskkill /f /im python.exe 2>nul

REM Start simple Python server
echo Starting server...
python -m http.server 8080 --directory src/main/webapp

pause
