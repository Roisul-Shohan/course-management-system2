# Gmail App Password Setup for Email Verification

## Step 1: Enable 2-Factor Authentication
1. Go to your Google Account settings: https://myaccount.google.com/
2. Click "Security" in the left sidebar
3. Under "Signing in to Google", click "2-Step Verification"
4. Follow the steps to enable 2FA if not already enabled

## Step 2: Generate App Password
1. Go back to Security settings
2. Under "Signing in to Google", click "App passwords"
3. Select "Mail" as the app
4. Select "Windows Computer" as the device
5. Click "Generate"
6. Copy the 16-character password (format: xxxx xxxx xxxx xxxx)

## Step 3: Update Email Backend
1. Open `email-backend.js`
2. Replace `your_gmail_app_password_here` with your generated app password
3. Replace `coursemanagement2025@gmail.com` with your actual Gmail address

## Step 4: Start Email Server
Run this command in terminal:
```bash
node email-backend.js
```

## Step 5: Test Email Delivery
1. Open your registration page
2. Register with a valid email
3. Check if verification email arrives in Gmail inbox
4. Check spam folder if not in inbox

## Important Notes:
- App passwords are different from your regular Gmail password
- Keep your app password secure and don't share it
- The email server must be running on port 3001 for the frontend to work
- Make sure your Gmail account allows "Less secure app access" or use App Passwords (recommended)
