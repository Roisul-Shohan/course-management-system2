@echo off
echo Starting Course Management System...
echo.
echo Compiling SimpleServer...
javac SimpleServer.java
if %ERRORLEVEL% NEQ 0 (
    echo Compilation failed!
    pause
    exit /b 1
)

echo Starting server on http://localhost:8080
echo Press Ctrl+C to stop the server
echo.
java SimpleServer
pause
