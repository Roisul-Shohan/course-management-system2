@echo off
setlocal enabledelayedexpansion

echo ======================================================
echo    Email Mode Switcher for Course Management System
echo ======================================================
echo.

echo This script allows you to switch between test email mode and real email mode.
echo.
echo 1. Test Email Mode (Ethereal) - No real emails are sent, preview links are provided
echo 2. Real Email Mode (Gmail) - Real emails are sent to users
echo.

set /p MODE=Enter your choice (1 or 2): 

if "%MODE%"=="1" (
    echo.
    echo Switching to Test Email Mode (Ethereal)...
    echo.
    echo This mode will:
    echo - Use Ethereal.email for testing
    echo - Not send real emails to users
    echo - Provide preview links to view the emails
    echo.
    echo Press any key to continue...
    pause > nul
    
    echo.
    echo Starting test email server...
    call run-test-email-server.bat
    
) else if "%MODE%"=="2" (
    echo.
    echo Switching to Real Email Mode (Gmail)...
    echo.
    echo This mode will:
    echo - Use your Gmail account to send emails
    echo - Send real emails to users
    echo - Require Gmail credentials (App Password)
    echo.
    
    if not exist email-backend.js (
        echo Error: email-backend.js not found.
        echo Please make sure all files are in place.
        goto :error
    )
    
    findstr /C:"coursemanagement101@gmail.com" email-backend.js >nul
    if %ERRORLEVEL% EQU 0 (
        echo Gmail credentials are not configured yet.
        echo Running setup-real-email.bat to configure email...
        call setup-real-email.bat
        if %ERRORLEVEL% NEQ 0 (
            echo Email setup failed. Please configure manually.
            goto :error
        )
    )
    
    echo.
    echo Would you like to test your email configuration before starting? (Y/N)
    set /p TEST_FIRST=
    
    if /i "%TEST_FIRST%"=="Y" (
        echo.
        echo Running email test...
        call test-real-email.bat
    )
    
    echo.
    echo Starting real email server...
    start "Email Server" cmd /c node email-backend.js
    
) else (
    echo.
    echo Invalid choice. Please enter 1 or 2.
    goto :error
)

echo.
echo Email server started successfully!
echo.
echo Would you like to start the main application server as well? (Y/N)
set /p START_MAIN=

if /i "%START_MAIN%"=="Y" (
    echo.
    echo Starting main application server...
    start "Main Server" cmd /c run-tomcat.bat
    
    echo.
    echo All servers started successfully!
    echo.
    echo - Main application server: http://localhost:8080
    echo - Email server: http://localhost:3001
)

echo.
echo Done! Press any key to exit...
pause > nul
goto :end

:error
echo.
echo Operation failed. Please check the error message above.
echo.
echo Press any key to exit...
pause > nul

:end
endlocal