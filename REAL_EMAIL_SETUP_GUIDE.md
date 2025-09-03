# Real Email Setup Guide for Course Management System

## Overview

This guide will help you set up real email functionality for your Course Management System. With this setup, the system will send actual verification emails to users when they register, allowing them to verify their email addresses.

## Prerequisites

1. A Gmail account that you will use to send verification emails
2. 2-Step Verification enabled on your Google account
3. An App Password generated for your Gmail account

## Step 1: Set Up Your Gmail Account

### Enable 2-Step Verification

1. Go to your Google Account: https://myaccount.google.com/
2. Click on "Security" in the left sidebar
3. Under "Signing in to Google", find "2-Step Verification" and click on it
4. Follow the steps to enable 2-Step Verification

### Generate an App Password

1. After enabling 2-Step Verification, go back to the Security page
2. Click on "App passwords" (under "Signing in to Google")
3. Select "Mail" as the app and "Windows Computer" as the device
4. Click "Generate"
5. Google will generate a 16-character password (format: xxxx xxxx xxxx xxxx)
6. **Copy this password** - you'll need it in the next step

## Step 2: Configure Your Email Settings

You have two options to configure the email settings:

### Option 1: Use the Setup Script (Recommended)

1. Run the following batch file:
   ```
   .\setup-real-email.bat
   ```
2. Follow the prompts to enter your Gmail address and App Password
3. The script will update your email configuration automatically
4. When asked, choose whether to test your configuration immediately

### Option 2: Edit the Configuration File Manually

1. Open the file `email-backend.js`
2. Find these lines (around line 10-15):
   ```javascript
   const transporter = nodemailer.createTransport({
       host: 'smtp.gmail.com',
       port: 587,
       secure: false,
       auth: {
           user: 'coursemanagement101@gmail.com',        // Your actual Gmail
           pass: process.env.GMAIL_APP_PASSWORD || 'asdfghjklqwertyu'  // Use environment variable or default
       },
       // ...
   });
   ```
3. Replace `'coursemanagement101@gmail.com'` with your Gmail address
4. Replace `'asdfghjklqwertyu'` with the App Password you generated

## Step 3: Test Your Email Configuration

After setting up your email configuration, you should test it to make sure it works correctly:

1. Run the following batch file:
   ```
   .\test-real-email.bat
   ```
2. The script will test your SMTP connection to Gmail
3. If the connection is successful, you'll be prompted to enter an email address to send a test verification email to
4. Enter your own email address (or another email you have access to) to receive the test email
5. Check your inbox for the test email

## Step 4: Start the Servers

Once your email configuration is set up and tested, you can start the servers:

1. Make sure all previous server instances are stopped
2. Run the following command to start both servers:
   ```
   .\start-all-servers.bat
   ```

## Troubleshooting

### Authentication Error

- If you see "Invalid login" or "Authentication failed" errors, double-check your App Password
- Make sure you're using the App Password, not your regular Gmail password
- Try generating a new App Password if the current one doesn't work

### Connection Issues

- Make sure your internet connection is working
- Check if your firewall or antivirus is blocking the connection to Gmail's SMTP server
- Try using a different Gmail account if possible

### Server Not Starting

- Make sure no other application is using port 3001
- Check if Node.js is installed correctly
- Try restarting your computer and trying again

### Gmail Security Settings

- If emails are not being sent, check your Gmail account for security alerts
- You might need to allow "less secure apps" in your Google account settings
- Check if Google has blocked the sign-in attempt and follow the instructions to allow it

## Important Notes

- The App Password is different from your regular Gmail password
- The App Password is a 16-character code without spaces
- You must have 2-Step Verification enabled on your Google account to generate an App Password
- The email server must be running on port 3001 for the verification system to work
- Both servers (main application and email server) must be running simultaneously
- Gmail has sending limits (e.g., 500 emails per day for regular accounts), so be mindful of this if you have many users