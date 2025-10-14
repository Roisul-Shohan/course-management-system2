# Course Management System - PowerShell Startup Script
# This script starts all required services for the application

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "    Course Management System - Startup Script" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[INFO] This script will start all required services:" -ForegroundColor Yellow
Write-Host "  1. MySQL Database Server" -ForegroundColor White
Write-Host "  2. Maven Tomcat Server (Java Web Application)" -ForegroundColor White
Write-Host "  3. Email Service (Java-based, integrated with web app)" -ForegroundColor White
Write-Host ""

# Step 1: Check and start MySQL
Write-Host "[STEP 1/3] Starting MySQL Database..." -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Gray

try {
    $mysqlService = Get-Service -Name "MySQL*" -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Running" }
    
    if ($mysqlService) {
        Write-Host "✅ MySQL is already running ($($mysqlService.Name))" -ForegroundColor Green
    } else {
        Write-Host "Starting MySQL service..." -ForegroundColor Yellow
        Start-Service -Name "MySQL80" -ErrorAction Stop
        Write-Host "✅ MySQL started successfully" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Failed to start MySQL. Please start it manually:" -ForegroundColor Red
    Write-Host "   - Open Services.msc and start MySQL80" -ForegroundColor White
    Write-Host "   - Or use MySQL Workbench" -ForegroundColor White
    Write-Host "   - Or run: Start-Service MySQL80" -ForegroundColor White
    Write-Host ""
    Read-Host "Press Enter to continue anyway or Ctrl+C to exit"
}

Write-Host ""

# Step 2: Compile and start Java application
Write-Host "[STEP 2/3] Compiling and Starting Java Web Application..." -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Gray

Write-Host "Cleaning and compiling project..." -ForegroundColor Yellow
try {
    $compileResult = & mvn clean compile 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Compilation failed. Error details:" -ForegroundColor Red
        Write-Host $compileResult -ForegroundColor Red
        Read-Host "Press Enter to continue anyway or Ctrl+C to exit"
    } else {
        Write-Host "✅ Compilation successful" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Maven not found or compilation error: $_" -ForegroundColor Red
    Read-Host "Press Enter to continue anyway or Ctrl+C to exit"
}

Write-Host ""
Write-Host "Starting Tomcat server..." -ForegroundColor Yellow
Write-Host "===============================================" -ForegroundColor Gray
Write-Host "[INFO] The web application will be available at: http://localhost:8080" -ForegroundColor Cyan
Write-Host "[INFO] Admin login - Username: admin, Password: admin123" -ForegroundColor Cyan
Write-Host "[INFO] Press Ctrl+C to stop the server when done" -ForegroundColor Yellow
Write-Host ""

Write-Host "Starting server in 3 seconds..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Start the Tomcat server
try {
    & mvn tomcat7:run
} catch {
    Write-Host "❌ Failed to start Tomcat server: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "       Course Management System - Stopped" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Read-Host "Press Enter to exit"
