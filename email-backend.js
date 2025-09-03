const express = require('express');
const nodemailer = require('nodemailer');
const cors = require('cors');

const app = express();
const PORT = 3001;

app.use(cors());
app.use(express.json());

// Gmail SMTP configuration
const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: 'coursemanagementsystem101@gmail.com',  // Your Gmail
        pass: 'itgqilaupwuqgebo'                       // Your App Password
    }
});

// Log configuration status
console.log('Email configuration:');
console.log(`- Gmail account: ${transporter.options.auth.user}`);
console.log('Email verification system is configured and ready to use.');

// Test SMTP connection on startup
transporter.verify((error, success) => {
    if (error) {
        console.log('SMTP connection failed:', error);
    } else {
        console.log('SMTP server is ready to send emails');
    }
});

// Send verification email endpoint
app.post('/send-email', async (req, res) => {
    const { email, fullName, verificationCode } = req.body;

    if (!email || !fullName || !verificationCode) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const mailOptions = {
        from: transporter.options.auth.user,
        to: email,
        subject: 'Email Verification - Course Management System',
        html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 10px;">
            <div style="text-align: center; margin-bottom: 30px;">
                <h1 style="color: #4a90e2; margin: 0;">Course Management System</h1>
                <p style="color: #666; margin: 5px 0;">Email Verification Required</p>
            </div>
            <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h2 style="color: #333; margin-top: 0;">Hello ${fullName}</h2>
                <p style="color: #555; line-height: 1.6;">
                    Thank you for registering with our Course Management System. 
                    To complete your registration, please verify your email address using the code below:
                </p>
                <div style="text-align: center; margin: 30px 0;">
                    <div style="background: #4a90e2; color: white; padding: 15px 30px; border-radius: 8px; display: inline-block; font-size: 24px; font-weight: bold; letter-spacing: 3px;">
                        ${verificationCode}
                    </div>
                </div>
                <p style="color: #555; line-height: 1.6;">
                    Enter this 6-digit code in the verification form to activate your account.
                </p>
                <div style="background: #fff3cd; border: 1px solid #ffeaa7; padding: 15px; border-radius: 5px; margin: 20px 0;">
                    <p style="margin: 0; color: #856404;">
                        <strong>⏰ Important:</strong> This verification code will expire in 2 minutes for security reasons.
                    </p>
                </div>
            </div>
            <div style="border-top: 1px solid #eee; padding-top: 20px; margin-top: 30px;">
                <p style="color: #888; font-size: 14px; margin: 0;">
                    If you didn't request this verification, please ignore this email.
                </p>
                <p style="color: #888; font-size: 14px; margin: 5px 0 0 0;">
                    Best regards,<br>
                    <strong>Course Management System Team</strong>
                </p>
            </div>
        </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        res.json({ success: true, message: 'Email sent successfully' });
    } catch (error) {
        console.error('Email sending failed:', error);
        res.status(500).json({ success: false, message: 'Failed to send email' });
    }
});

// Root endpoint
app.get('/', (req, res) => {
    res.send(`
        <html>
            <head>
                <title>Email Verification Server</title>
                <style>
                    body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
                    h1 { color: #4a90e2; }
                    .info { background: #f8f9fa; padding: 15px; border-radius: 5px; margin: 15px 0; }
                    .endpoint { background: #e8f4ff; padding: 10px; border-radius: 5px; margin: 10px 0; font-family: monospace; }
                </style>
            </head>
            <body>
                <h1>Email Verification Server</h1>
                <div class="info">
                    <p>This server is configured to send verification emails for the Course Management System.</p>
                    <p>Status: Running on port ${PORT}</p>
                    <p>Email account: ${transporter.options.auth.user}</p>
                </div>
                <h2>Available Endpoints:</h2>
                <div class="endpoint">
                    <strong>POST /send-email</strong>
                    <p>Sends a verification email with the provided code.</p>
                    <p>Required JSON body parameters:</p>
                    <ul>
                        <li>email: Recipient email address</li>
                        <li>fullName: Recipient's name</li>
                        <li>verificationCode: The verification code to send</li>
                    </ul>
                </div>
            </body>
        </html>
    `);
});

// Start server
app.listen(PORT, () => {
    console.log(`Email server running on http://localhost:${PORT}`);
    console.log('Ready to send verification emails via Gmail SMTP');
});
