# Email Verification Setup Guide

## Overview
This guide explains how to set up the email verification system for the Course Management System. The system uses Gmail SMTP to send verification emails to users during registration.

## Prerequisites
1. A Gmail account
2. Gmail App Password (not your regular Gmail password)

## Setting Up Gmail App Password
1. Go to your Google Account settings: https://myaccount.google.com/
2. Click "Security" in the left sidebar
3. Under "Signing in to Google", click "2-Step Verification" and enable it if not already enabled
4. Go back to Security settings
5. Under "Signing in to Google", click "App passwords"
6. Select "Mail" as the app and "Windows Computer" as the device
7. Click "Generate"
8. Copy the 16-character password (format: xxxx xxxx xxxx xxxx)

## Starting the Servers

### Option 1: Using the All-in-One Starter (Recommended)
Run the following command in the terminal:
```
.\start-all-servers.bat
```
This will:
1. Prompt you for your Gmail address and App Password
2. Start the email server with your credentials
3. Start the main application server

### Option 2: Starting Servers Separately
1. Start the email server with credentials:
```
.\start-email-server-with-password.bat
```
2. Start the main application server:
```
.\run-server.bat
```

## Verifying Setup
1. Open http://localhost:8080 in your browser
2. Register a new account with a valid email address
3. You should receive a verification email with a 6-digit code
4. Enter the code in the verification form

## Troubleshooting

### Email Not Sending
1. Check that both servers are running (main server on port 8080, email server on port 3001)
2. Verify that you've entered the correct Gmail address and App Password
3. Check your Gmail account settings to ensure less secure apps are allowed or that you're using an App Password
4. Check the terminal output for any error messages

### Invalid Credentials
If you see "Invalid credentials" or authentication errors in the terminal:
1. Make sure you're using an App Password, not your regular Gmail password
2. Regenerate your App Password and try again
3. Verify that 2-Step Verification is enabled on your Gmail account

## Important Notes
- The email server must be running on port 3001 for the verification system to work
- App passwords are 16 characters long without spaces
- Keep your App Password secure and don't share it
- The verification code expires after 2 minutes