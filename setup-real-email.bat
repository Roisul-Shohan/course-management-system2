@echo off
setlocal enabledelayedexpansion

echo ======================================================
echo    Setting up Real Email for Course Management System
echo ======================================================
echo.

echo This script will help you configure your Gmail account for sending real verification emails.
echo You will need to provide your Gmail address and an App Password (not your regular password).
echo.

echo If you don't have an App Password yet, please follow these steps:
echo 1. Go to your Google Account: https://myaccount.google.com/
echo 2. Click on "Security" in the left sidebar
echo 3. Under "Signing in to Google", make sure "2-Step Verification" is enabled
echo 4. After enabling 2-Step Verification, go back to the Security page
echo 5. Click on "App passwords" (under "Signing in to Google")
echo 6. Select "Mail" as the app and "Windows Computer" as the device
echo 7. Click "Generate" and copy the 16-character password
echo.
echo Press any key to continue when you have your Gmail and App Password ready...
pause > nul

echo.
set /p GMAIL_ADDRESS=Enter your Gmail address: 
echo.
echo Enter your Gmail App Password (16 characters without spaces):
set /p GMAIL_APP_PASSWORD=

echo.
echo Updating email configuration...

:: Create a temporary file with the updated configuration
(for /f "usebackq delims=" %%a in ("email-backend.js") do (
    set "line=%%a"
    echo !line:coursemanagement101@gmail.com=%GMAIL_ADDRESS%! | findstr /v "coursemanagement101@gmail.com" > nul
    if !errorlevel! equ 0 (
        echo !line:coursemanagement101@gmail.com=%GMAIL_ADDRESS%!
    ) else (
        echo !line:asdfghjklqwertyu=%GMAIL_APP_PASSWORD%! | findstr /v "asdfghjklqwertyu" > nul
        if !errorlevel! equ 0 (
            echo !line:asdfghjklqwertyu=%GMAIL_APP_PASSWORD%!
        ) else (
            echo !line!
        )
    )
)) > email-backend.js.tmp

:: Replace the original file with the updated one
move /y email-backend.js.tmp email-backend.js

echo.
echo Configuration updated successfully!
echo.
echo To start the servers with your real email configuration, run:
echo .\start-all-servers.bat
echo.

:: Create a simple test script to verify the configuration
echo @echo off > test-email-config.bat
echo echo Testing your email configuration... >> test-email-config.bat
echo echo. >> test-email-config.bat
echo echo This will start the email server and attempt to connect to Gmail SMTP. >> test-email-config.bat
echo echo If successful, you'll see "SMTP server is ready to send emails" in the output. >> test-email-config.bat
echo echo. >> test-email-config.bat
echo node email-backend.js >> test-email-config.bat
echo pause >> test-email-config.bat

:: Create a comprehensive test script for sending a real test email
if not exist test-real-email.js (
    echo Creating test-real-email.js script...
    echo const nodemailer = require('nodemailer'); > test-real-email.js
    echo const readline = require('readline'); >> test-real-email.js
    echo. >> test-real-email.js
    echo // Create readline interface for user input >> test-real-email.js
    echo const rl = readline.createInterface({ >> test-real-email.js
    echo   input: process.stdin, >> test-real-email.js
    echo   output: process.stdout >> test-real-email.js
    echo }); >> test-real-email.js
    echo. >> test-real-email.js
    echo // Function to get user input >> test-real-email.js
    echo function askQuestion(query) { >> test-real-email.js
    echo   return new Promise(resolve =^> rl.question(query, resolve)); >> test-real-email.js
    echo } >> test-real-email.js
    echo. >> test-real-email.js
    echo async function main() { >> test-real-email.js
    echo   try { >> test-real-email.js
    echo     console.log('======================================================'); >> test-real-email.js
    echo     console.log('    Testing Real Email Configuration'); >> test-real-email.js
    echo     console.log('======================================================'); >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Get email configuration from email-backend.js >> test-real-email.js
    echo     const fs = require('fs'); >> test-real-email.js
    echo     const emailBackendContent = fs.readFileSync('email-backend.js', 'utf8'); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Extract Gmail credentials using regex >> test-real-email.js
    echo     const userMatch = emailBackendContent.match(/user: ['"](.*?)['"]/);
    echo     const passMatch = emailBackendContent.match(/pass: process\.env\.GMAIL_APP_PASSWORD \|\| ['"](.*?)['"]/);
    echo     >> test-real-email.js
    echo     if (!userMatch ^|^| !passMatch) { >> test-real-email.js
    echo       console.error('Could not find Gmail credentials in email-backend.js'); >> test-real-email.js
    echo       process.exit(1); >> test-real-email.js
    echo     } >> test-real-email.js
    echo     >> test-real-email.js
    echo     const gmailUser = userMatch[1]; >> test-real-email.js
    echo     const gmailPass = passMatch[1]; >> test-real-email.js
    echo     >> test-real-email.js
    echo     console.log(`Using Gmail account: ${gmailUser}`); >> test-real-email.js
    echo     console.log('Using App Password: ' + '*'.repeat(gmailPass.length)); >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Create transporter >> test-real-email.js
    echo     const transporter = nodemailer.createTransport({ >> test-real-email.js
    echo       host: 'smtp.gmail.com', >> test-real-email.js
    echo       port: 587, >> test-real-email.js
    echo       secure: false, >> test-real-email.js
    echo       auth: { >> test-real-email.js
    echo         user: gmailUser, >> test-real-email.js
    echo         pass: gmailPass >> test-real-email.js
    echo       }, >> test-real-email.js
    echo       tls: { >> test-real-email.js
    echo         rejectUnauthorized: false >> test-real-email.js
    echo       } >> test-real-email.js
    echo     }); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Test SMTP connection >> test-real-email.js
    echo     console.log('Testing SMTP connection...'); >> test-real-email.js
    echo     await transporter.verify(); >> test-real-email.js
    echo     console.log('✓ SMTP connection successful!'); >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Ask for test email recipient >> test-real-email.js
    echo     const testEmail = await askQuestion('Enter an email address to send a test verification email to: '); >> test-real-email.js
    echo     const testName = await askQuestion('Enter a name for the test recipient: '); >> test-real-email.js
    echo     const testCode = Math.floor(100000 + Math.random() * 900000).toString(); // 6-digit code >> test-real-email.js
    echo     >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     console.log(`Sending test verification email to ${testEmail} with code ${testCode}...`); >> test-real-email.js
    echo     >> test-real-email.js
    echo     // Send test email >> test-real-email.js
    echo     const mailOptions = { >> test-real-email.js
    echo       from: gmailUser, >> test-real-email.js
    echo       to: testEmail, >> test-real-email.js
    echo       subject: 'Test Verification Email - Course Management System', >> test-real-email.js
    echo       html: ` >> test-real-email.js
    echo       ^<div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 10px;"^> >> test-real-email.js
    echo           ^<div style="text-align: center; margin-bottom: 30px;"^> >> test-real-email.js
    echo               ^<h1 style="color: #4a90e2; margin: 0;"^>Course Management System^</h1^> >> test-real-email.js
    echo               ^<p style="color: #666; margin: 5px 0;"^>Test Verification Email^</p^> >> test-real-email.js
    echo           ^</div^> >> test-real-email.js
    echo           >> test-real-email.js
    echo           ^<div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;"^> >> test-real-email.js
    echo               ^<h2 style="color: #333; margin-top: 0;"^>Hello ${testName}!^</h2^> >> test-real-email.js
    echo               ^<p style="color: #555; line-height: 1.6;"^> >> test-real-email.js
    echo                   This is a test email to verify your Gmail configuration is working correctly. >> test-real-email.js
    echo                   If you received this email, your setup is successful! >> test-real-email.js
    echo               ^</p^> >> test-real-email.js
    echo               >> test-real-email.js
    echo               ^<div style="text-align: center; margin: 30px 0;"^> >> test-real-email.js
    echo                   ^<div style="background: #4a90e2; color: white; padding: 15px 30px; border-radius: 8px; display: inline-block; font-size: 24px; font-weight: bold; letter-spacing: 3px;"^> >> test-real-email.js
    echo                       ${testCode} >> test-real-email.js
    echo                   ^</div^> >> test-real-email.js
    echo               ^</div^> >> test-real-email.js
    echo               >> test-real-email.js
    echo               ^<p style="color: #555; line-height: 1.6;"^> >> test-real-email.js
    echo                   This is your test verification code. In a real scenario, users would enter this code to verify their email. >> test-real-email.js
    echo               ^</p^> >> test-real-email.js
    echo           ^</div^> >> test-real-email.js
    echo           >> test-real-email.js
    echo           ^<div style="border-top: 1px solid #eee; padding-top: 20px; margin-top: 30px;"^> >> test-real-email.js
    echo               ^<p style="color: #888; font-size: 14px; margin: 5px 0 0 0;"^> >> test-real-email.js
    echo                   Best regards,^<br^> >> test-real-email.js
    echo                   ^<strong^>Course Management System Team^</strong^> >> test-real-email.js
    echo               ^</p^> >> test-real-email.js
    echo           ^</div^> >> test-real-email.js
    echo       ^</div^> >> test-real-email.js
    echo       ` >> test-real-email.js
    echo     }; >> test-real-email.js
    echo     >> test-real-email.js
    echo     const info = await transporter.sendMail(mailOptions); >> test-real-email.js
    echo     console.log('✓ Test email sent successfully!'); >> test-real-email.js
    echo     console.log(`Message ID: ${info.messageId}`); >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     console.log('Your Gmail configuration is working correctly. You can now use the system with real email verification.'); >> test-real-email.js
    echo     >> test-real-email.js
    echo   } catch (error) { >> test-real-email.js
    echo     console.error('Error:', error.message); >> test-real-email.js
    echo     console.log(); >> test-real-email.js
    echo     console.log('Troubleshooting tips:'); >> test-real-email.js
    echo     console.log('1. Make sure you\'re using an App Password, not your regular Gmail password'); >> test-real-email.js
    echo     console.log('2. Verify that 2-Step Verification is enabled on your Google account'); >> test-real-email.js
    echo     console.log('3. Check your internet connection'); >> test-real-email.js
    echo     console.log('4. Make sure your Gmail account doesn\'t have additional security restrictions'); >> test-real-email.js
    echo     console.log('5. Try generating a new App Password'); >> test-real-email.js
    echo   } finally { >> test-real-email.js
    echo     rl.close(); >> test-real-email.js
    echo   } >> test-real-email.js
    echo } >> test-real-email.js
    echo >> test-real-email.js
    echo main(); >> test-real-email.js
)

:: Create a batch file to run the test-real-email.js script
if not exist test-real-email.bat (
    echo Creating test-real-email.bat script...
    echo @echo off > test-real-email.bat
    echo echo ====================================================== >> test-real-email.bat
    echo echo    Testing Real Email for Course Management System >> test-real-email.bat
    echo echo ====================================================== >> test-real-email.bat
    echo echo. >> test-real-email.bat
    echo echo This script will test your Gmail configuration by sending a real test email. >> test-real-email.bat
    echo echo Make sure you have already set up your Gmail credentials using setup-real-email.bat. >> test-real-email.bat
    echo echo. >> test-real-email.bat
    echo echo Press any key to continue... >> test-real-email.bat
    echo pause ^> nul >> test-real-email.bat
    echo echo. >> test-real-email.bat
    echo echo Running email test... >> test-real-email.bat
    echo node test-real-email.js >> test-real-email.bat
    echo echo. >> test-real-email.bat
    echo echo Test completed. Press any key to exit... >> test-real-email.bat
    echo pause ^> nul >> test-real-email.bat
)

echo Would you like to test your email configuration now? (Y/N)
set /p TEST_NOW=

if /i "%TEST_NOW%"=="Y" (
    echo.
    echo Starting email server to test configuration...
    echo.
    call test-email-config.bat
) else (
    echo.
    echo You can test your configuration later by running:
    echo .\test-email-config.bat
    echo.
    echo Press any key to exit...
    pause > nul
)