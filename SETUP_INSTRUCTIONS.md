# Email Verification Setup Instructions

## IMPORTANT: You need a REAL Gmail account to send emails

### Step 1: Use Your Own Gmail Account
1. Open `email-backend.js`
2. Replace `YOUR_REAL_GMAIL@gmail.com` with your actual Gmail address
3. Example: `myemail@gmail.com`

### Step 2: Generate Gmail App Password
1. Go to your Gmail account settings
2. Enable 2-Factor Authentication (required)
3. Go to Security → App Passwords
4. Generate new app password for "Mail"
5. Copy the 16-character password (format: xxxx xxxx xxxx xxxx)

### Step 3: Update Email Backend
Replace in `email-backend.js`:
```javascript
auth: {
    user: 'your-actual-email@gmail.com',     // Your real Gmail
    pass: 'your-16-char-app-password'        // Your app password
}
```

### Step 4: Start Email Server
```bash
node email-backend.js
```

### Step 5: Test Registration
- Open registration page
- Register with any email address
- Verification email will be sent from YOUR Gmail account
- User receives email in their inbox

## Why This is Needed:
- Gmail requires real account credentials to send emails
- Fake accounts like "coursemanagement2025@gmail.com" don't exist
- Your Gmail account will send verification emails to users
- This is how professional websites work (they use real SMTP accounts)

## Security Note:
- Use App Passwords (not your regular Gmail password)
- Keep your credentials secure
- Don't share your app password
