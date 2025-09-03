# Course Management System - Tomcat Setup Script

# Check if Maven is installed
$mavenCheck = $null
try {
    $mavenCheck = mvn -version
    Write-Host "Maven is installed." -ForegroundColor Green
} catch {
    Write-Host "Maven is not installed or not in PATH. Please install Maven first." -ForegroundColor Red
    Write-Host "Follow the instructions in TOMCAT_DEPLOYMENT_GUIDE.md" -ForegroundColor Yellow
    exit 1
}

# Check if Tomcat is installed
$tomcatPath = "C:\Program Files\Apache\Tomcat"
if (-not (Test-Path $tomcatPath)) {
    Write-Host "Apache Tomcat not found at $tomcatPath" -ForegroundColor Red
    Write-Host "Please install Tomcat first. Follow the instructions in TOMCAT_DEPLOYMENT_GUIDE.md" -ForegroundColor Yellow
    exit 1
}

# Build the project
Write-Host "Building the project..." -ForegroundColor Cyan
mvn clean package

if (-not $?) {
    Write-Host "Maven build failed. Please check the errors above." -ForegroundColor Red
    exit 1
}

# Check if the WAR file was created
$warFile = "target\course-management-system-1.0.0.war"
if (-not (Test-Path $warFile)) {
    Write-Host "WAR file not found at $warFile" -ForegroundColor Red
    exit 1
}

# Deploy to Tomcat
Write-Host "Deploying to Tomcat..." -ForegroundColor Cyan
Copy-Item $warFile "$tomcatPath\webapps\"

# Start Tomcat
Write-Host "Starting Tomcat..." -ForegroundColor Cyan
Start-Process "$tomcatPath\bin\startup.bat"

# Wait for deployment
Write-Host "Waiting for deployment to complete..." -ForegroundColor Cyan
Start-Sleep -Seconds 10

# Open browser
Write-Host "Opening application in browser..." -ForegroundColor Green
Start-Process "http://localhost:8080/course-management-system-1.0.0/"

Write-Host "Deployment complete!" -ForegroundColor Green
Write-Host "Access your application at: http://localhost:8080/course-management-system-1.0.0/" -ForegroundColor Green
Write-Host "
Demo Login Credentials:" -ForegroundColor Cyan
Write-Host "Admin: username=admin, password=admin123" -ForegroundColor Yellow
Write-Host "Teacher: username=teacher1, password=teacher123" -ForegroundColor Yellow
Write-Host "Student: username=student1, password=student123" -ForegroundColor Yellow