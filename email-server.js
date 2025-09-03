const express = require('express');
const nodemailer = require('nodemailer');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');
const fs = require('fs');
const bcrypt = require('bcrypt');

const app = express();
const PORT = process.env.PORT || 8080;

// Middleware
app.use(cors());
app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'src/main/webapp')));

// Gmail SMTP Configuration
const EMAIL_CONFIG = {
    service: 'gmail',
    auth: {
        user: 'your-email@gmail.com', // Replace with your Gmail
        pass: 'your-app-password'     // Replace with your Gmail App Password
    }
};

const transporter = nodemailer.createTransport(EMAIL_CONFIG);

// In-memory storage
const verificationCodes = new Map(); // userId -> { code, expiry }
const pendingUsers = new Map();       // userId -> user object

// Load previously verified users on startup
let verifiedUsers = [];
try {
    const data = fs.readFileSync('pending_users.json', 'utf8');
    verifiedUsers = JSON.parse(data);
} catch (e) {
    verifiedUsers = [];
}

// Helper functions
function generateVerificationCode() {
    return Math.floor(100000 + Math.random() * 900000).toString();
}

function saveVerifiedUsers() {
    fs.writeFileSync('pending_users.json', JSON.stringify(verifiedUsers, null, 2));
}

// Cleanup expired verification codes every minute
setInterval(() => {
    const now = Date.now();
    for (const [userId, data] of verificationCodes.entries()) {
        if (now > data.expiry) {
            verificationCodes.delete(userId);
            pendingUsers.delete(userId);
        }
    }
}, 60 * 1000);

// Routes

// Register user
app.post('/api/register', async (req, res) => {
    try {
        const { fullName, email, username, password, role, phone, department } = req.body;

        // Validation
        if (!fullName || !email || !username || !password || !role || !phone || !department) {
            return res.json({ success: false, message: 'All fields are required' });
        }

        // Check duplicates in memory
        const duplicateInMemory = Array.from(pendingUsers.values()).find(u => u.email === email || u.username === username);
        const duplicateInFile = verifiedUsers.find(u => u.email === email || u.username === username);

        if (duplicateInMemory || duplicateInFile) {
            return res.json({ success: false, message: 'Email or username already exists' });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Store user
        const userId = Date.now().toString();
        pendingUsers.set(userId, {
            id: userId,
            fullName,
            email,
            username,
            password: hashedPassword,
            role,
            phone,
            department,
            status: 'pending_verification',
            registrationDate: new Date().toISOString()
        });

        // Generate verification code (expires in 15 minutes)
        const verificationCode = generateVerificationCode();
        verificationCodes.set(userId, {
            code: verificationCode,
            expiry: Date.now() + (15 * 60 * 1000)
        });

        // Send verification email
        const mailOptions = {
            from: EMAIL_CONFIG.auth.user,
            to: email,
            subject: 'Email Verification - Course Management System',
            html: `
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                    <h2 style="color: #2c3e50;">Email Verification Required</h2>
                    <p>Dear ${fullName},</p>
                    <p>Thank you for registering with our Course Management System. Please verify your email using the code below:</p>
                    <div style="background-color: #f8f9fa; padding: 20px; text-align: center; margin: 20px 0;">
                        <h1 style="color: #007bff; font-size: 32px; margin: 0;">${verificationCode}</h1>
                    </div>
                    <p>This verification code will expire in 15 minutes.</p>
                    <p>If you didn't create this account, please ignore this email.</p>
                    <p>Best regards,<br>Course Management System Team</p>
                </div>
            `
        };

        await transporter.sendMail(mailOptions);

        res.json({
            success: true,
            message: 'Registration successful! Please check your email for verification code.',
            userId
        });

    } catch (error) {
        console.error('Registration error:', error);
        res.json({
            success: false,
            message: 'Failed to send verification email. Please check your email configuration.'
        });
    }
});

// Verify email
app.post('/api/verify-email', (req, res) => {
    try {
        const { verificationCode, userId } = req.body;

        if (!verificationCode || !userId) {
            return res.json({ success: false, message: 'Verification code and user ID are required' });
        }

        const storedCode = verificationCodes.get(userId);
        const user = pendingUsers.get(userId);

        if (!storedCode || !user) {
            return res.json({ success: false, message: 'Invalid verification code or user not found' });
        }

        if (Date.now() > storedCode.expiry) {
            verificationCodes.delete(userId);
            pendingUsers.delete(userId);
            return res.json({ success: false, message: 'Verification code has expired' });
        }

        if (verificationCode !== storedCode.code) {
            return res.json({ success: false, message: 'Invalid verification code' });
        }

        // Update user status
        user.status = 'pending_approval';
        user.emailVerified = true;
        user.verificationDate = new Date().toISOString();

        // Move to verified users array
        verifiedUsers.push(user);
        saveVerifiedUsers();

        // Clean up
        verificationCodes.delete(userId);
        pendingUsers.delete(userId);

        res.json({ success: true, message: 'Email verified successfully! Your account is now pending admin approval.' });

    } catch (error) {
        console.error('Verification error:', error);
        res.json({ success: false, message: 'Internal server error' });
    }
});

// Get pending users for admin
app.get('/api/admin/pending-users', (req, res) => {
    try {
        const pending = verifiedUsers.filter(u => u.status === 'pending_approval' && u.emailVerified);
        res.json(pending);
    } catch (error) {
        console.error(error);
        res.json([]);
    }
});

// Approve user
app.post('/api/admin/approve-user', async (req, res) => {
    try {
        const { userId, adminUsername } = req.body;
        const user = verifiedUsers.find(u => u.id === userId);

        if (!user) {
            return res.json({ success: false, message: 'User not found' });
        }

        user.status = 'approved';
        user.approvedBy = adminUsername;
        user.approvedDate = new Date().toISOString();

        // Save updated users
        saveVerifiedUsers();

        // Send welcome email
        const mailOptions = {
            from: EMAIL_CONFIG.auth.user,
            to: user.email,
            subject: 'Welcome to Course Management System - Account Approved!',
            html: `
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                    <h2 style="color: #28a745;">Welcome to Course Management System!</h2>
                    <p>Dear ${user.fullName},</p>
                    <p>Congratulations! Your account has been approved by our administrator.</p>
                    <div style="background-color: #d4edda; padding: 15px; border-left: 4px solid #28a745; margin: 20px 0;">
                        <p><strong>Account Details:</strong></p>
                        <p>Role: ${user.role}</p>
                        <p>Status: Approved</p>
                        <p>Approval Date: ${new Date().toLocaleDateString()}</p>
                    </div>
                    <p>You can now log in to the system and access all features available for your role.</p>
                    <p>If you have any questions, please contact our support team.</p>
                    <p>Best regards,<br>Course Management System Team</p>
                </div>
            `
        };

        await transporter.sendMail(mailOptions);

        res.json({ success: true, message: 'User approved successfully and welcome email sent' });

    } catch (error) {
        console.error('Approval error:', error);
        res.json({ success: false, message: 'Failed to approve user' });
    }
});

// Start server
app.listen(PORT, () => {
    console.log(`🚀 Course Management System Server running at http://localhost:${PORT}`);
    console.log(`📧 Email service: ${EMAIL_CONFIG.auth.user}`);
    console.log(`⚠️  IMPORTANT: Update email credentials in email-server.js`);
});
