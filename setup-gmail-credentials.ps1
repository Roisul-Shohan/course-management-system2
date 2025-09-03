# Gmail Credentials Setup Script for Course Management System

# Clear screen
Clear-Host

Write-Host "Gmail Credentials Setup for Course Management System" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host ""

# Check if email-backend.js exists
if (-not (Test-Path "email-backend.js")) {
    Write-Host "Error: email-backend.js not found in the current directory." -ForegroundColor Red
    Write-Host "Please run this script from the root directory of the Course Management System." -ForegroundColor Yellow
    exit 1
}

# Prompt for Gmail credentials
Write-Host "Please enter your Gmail credentials for sending verification emails:" -ForegroundColor Green
Write-Host "NOTE: You need to use an App Password if you have 2FA enabled (recommended)." -ForegroundColor Yellow
Write-Host "See setup-gmail-credentials.md for instructions on creating an App Password." -ForegroundColor Yellow
Write-Host ""

$gmailAddress = Read-Host "Enter your Gmail address"
$gmailPassword = Read-Host "Enter your Gmail App Password" -AsSecureString

# Convert secure string to plain text (only for file writing)
$BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($gmailPassword)
$plainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)

# Read the current email-backend.js file
$emailBackendContent = Get-Content -Path "email-backend.js" -Raw

# Replace the Gmail credentials
$updatedContent = $emailBackendContent -replace "user: 'roisul192@gmail\.com',", "user: '$gmailAddress',"
$updatedContent = $updatedContent -replace "pass: process\.env\.GMAIL_APP_PASSWORD \|\| 'your_gmail_app_password_here'", "pass: '$plainPassword'"

# Write the updated content back to the file
Set-Content -Path "email-backend.js" -Value $updatedContent

# Verify the changes
Write-Host ""
Write-Host "Gmail credentials have been updated successfully!" -ForegroundColor Green
Write-Host "Email server is now configured to use: $gmailAddress" -ForegroundColor Green

# Create a batch file to run the email server
$batchContent = @"
@echo off
echo Starting Email Server with configured Gmail account: $gmailAddress
echo.
node email-backend.js
pause
"@

Set-Content -Path "start-email-server.bat" -Value $batchContent

Write-Host ""
Write-Host "A new batch file 'start-email-server.bat' has been created." -ForegroundColor Cyan
Write-Host "Run this file to start the email server with your credentials." -ForegroundColor Cyan

Write-Host ""
Write-Host "Would you like to start the email server now? (Y/N)" -ForegroundColor Yellow
$startNow = Read-Host

if ($startNow -eq "Y" -or $startNow -eq "y") {
    Write-Host "Starting email server..." -ForegroundColor Cyan
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c start-email-server.bat"
    Write-Host "Email server started in a new window." -ForegroundColor Green
} else {
    Write-Host "You can start the email server later by running 'start-email-server.bat'" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Setup complete!" -ForegroundColor Green