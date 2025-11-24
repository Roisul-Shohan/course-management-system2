const express = require('express');
const nodemailer = require('nodemailer');
const cors = require('cors');

const app = express();
const PORT = 3001;

app.use(cors());
app.use(express.json());

// Gmail SMTP configuration with explicit settings
const transporter = nodemailer.createTransport({
    host: 'smtp.gmail.com',
    port: 587,
    secure: false, // true for 465, false for other ports
    auth: {
        user: 'coursemanagementsystem101@gmail.com',
        pass: 'mowtrehlsdyymfve' // App-specific password
    },
    tls: {
        rejectUnauthorized: false
    }
});

// Log configuration status
console.log('Email configuration:');
console.log(`- Gmail account: ${transporter.options.auth.user}`);
console.log(`- SMTP Host: ${transporter.options.host}:${transporter.options.port}`);
console.log('Email verification system is configured and ready to use.');

// Test SMTP connection on startup with detailed logging
transporter.verify((error, success) => {
    if (error) {
        console.log('❌ SMTP connection failed!');
        console.log('Error code:', error.code);
        console.log('Error message:', error.message);
        console.log('Response code:', error.responseCode);
        console.log('');
        console.log('🔧 Troubleshooting steps:');
        console.log('1. Verify Gmail account has 2FA enabled');
        console.log('2. Generate new App Password in Gmail Security settings');
        console.log('3. Update the password in this file');
        console.log('');
    } else {
        console.log('✅ SMTP server connection verified successfully!');
        console.log('📧 Ready to send emails via Gmail');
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
        const result = await transporter.sendMail(mailOptions);
        console.log(`✅ Verification email sent successfully to ${email}`);
        console.log('Message ID:', result.messageId);
        res.json({ success: true, message: 'Email sent successfully', messageId: result.messageId });
    } catch (error) {
        console.error('❌ Email sending failed:', error.message);
        console.error('Error code:', error.code);
        console.error('Full error:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Failed to send email', 
            error: error.code,
            details: error.message 
        });
    }
});

// Password reset email endpoint
app.post('/send-password-reset', async (req, res) => {
    const { email, fullName, resetCode } = req.body;

    if (!email || !fullName || !resetCode) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const mailOptions = {
        from: transporter.options.auth.user,
        to: email,
        subject: 'Password Reset - Course Management System',
        html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 10px;">
            <div style="text-align: center; margin-bottom: 30px;">
                <h1 style="color: #dc3545; margin: 0;">Course Management System</h1>
                <p style="color: #666; margin: 5px 0;">Password Reset Request</p>
            </div>
            <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h2 style="color: #333; margin-top: 0;">Hello ${fullName}</h2>
                <p style="color: #555; line-height: 1.6;">
                    You have requested to reset your password. Use the reset code below to complete the process:
                </p>
                <div style="text-align: center; margin: 30px 0;">
                    <div style="background: #dc3545; color: white; padding: 15px 30px; border-radius: 8px; display: inline-block; font-size: 24px; font-weight: bold; letter-spacing: 3px;">
                        ${resetCode}
                    </div>
                </div>
                <p style="color: #555; line-height: 1.6;">
                    Enter this code to reset your password.
                </p>
                <div style="background: #f8d7da; border: 1px solid #f5c6cb; padding: 15px; border-radius: 5px; margin: 20px 0;">
                    <p style="margin: 0; color: #721c24;">
                        <strong>⏰ Important:</strong> This reset code will expire in 15 minutes for security reasons.
                    </p>
                </div>
            </div>
        </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        console.log(`✅ Password reset email sent to ${email}`);
        res.json({ success: true, message: 'Password reset email sent successfully' });
    } catch (error) {
        console.error('❌ Password reset email failed:', error);
        res.status(500).json({ success: false, message: 'Failed to send password reset email' });
    }
});

// Approval email endpoint
app.post('/send-approval-email', async (req, res) => {
    const { email, fullName, courseTitle } = req.body;

    if (!email || !fullName) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const mailOptions = {
        from: transporter.options.auth.user,
        to: email,
        subject: 'Account Approved - Course Management System',
        html: `
        <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 10px;">
            <div style="text-align: center; margin-bottom: 30px;">
                <h1 style="color: #28a745; margin: 0;">Course Management System</h1>
                <p style="color: #666; margin: 5px 0;">Account Approved</p>
            </div>
            <div style="background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0;">
                <h2 style="color: #333; margin-top: 0;">Hello ${fullName}</h2>
                <p style="color: #555; line-height: 1.6;">
                    Congratulations! Your account has been approved by our administrator.
                </p>
                <div style="background: #d4edda; border: 1px solid #c3e6cb; padding: 15px; border-radius: 5px; margin: 20px 0;">
                    <p style="margin: 0; color: #155724;">
                        <strong>✅ Your account is now active!</strong> You can log in and access all features.
                    </p>
                </div>
            </div>
        </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        console.log(`✅ Approval email sent to ${email}`);
        res.json({ success: true, message: 'Approval email sent successfully' });
    } catch (error) {
        console.error('❌ Approval email failed:', error);
        res.status(500).json({ success: false, message: 'Failed to send approval email' });
    }
});

// Teacher Assignment Email - Professional Template
app.post('/send-teacher-assignment', async (req, res) => {
    const { email, teacherName, courseCode, courseName, assignedDate, adminName } = req.body;

    if (!email || !teacherName || !courseCode || !courseName) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const mailOptions = {
        from: transporter.options.auth.user,
        to: email,
        subject: `Course Assignment Notification - ${courseCode}`,
        html: `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 650px; margin: 0 auto; background: #ffffff; border: 1px solid #e1e5e9; border-radius: 12px; overflow: hidden;">
            <!-- Header -->
            <div style="background: linear-gradient(135deg, #4a90e2 0%, #357abd 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: #ffffff; margin: 0; font-size: 28px; font-weight: 300;">Course Management System</h1>
                <p style="color: #e8f2ff; margin: 8px 0 0 0; font-size: 16px;">Academic Affairs Department</p>
            </div>
            
            <!-- Main Content -->
            <div style="padding: 40px 30px;">
                <h2 style="color: #2c3e50; margin: 0 0 20px 0; font-size: 24px; font-weight: 600;">Course Assignment Notification</h2>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">Dear Professor ${teacherName},</p>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">
                    We are pleased to inform you that you have been assigned as the instructor for the following course:
                </p>
                
                <!-- Course Details Card -->
                <div style="background: #f8fbff; border: 2px solid #4a90e2; border-radius: 10px; padding: 25px; margin: 25px 0;">
                    <h3 style="color: #4a90e2; margin: 0 0 15px 0; font-size: 20px; font-weight: 600;">📚 Course Details</h3>
                    <table style="width: 100%; border-collapse: collapse;">
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600; width: 140px;">Course Code:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseCode}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Course Name:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseName}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Assignment Date:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${assignedDate || new Date().toLocaleDateString()}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Assigned By:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${adminName || 'Academic Administration'}</td>
                        </tr>
                    </table>
                </div>
                
                <!-- Next Steps -->
                <div style="background: #f0f8ff; border-left: 4px solid #4a90e2; padding: 20px; margin: 25px 0; border-radius: 0 8px 8px 0;">
                    <h4 style="color: #2c3e50; margin: 0 0 15px 0; font-size: 18px;">📋 Next Steps</h4>
                    <ul style="color: #34495e; margin: 0; padding-left: 20px; line-height: 1.8;">
                        <li>Log into the Course Management System to access your course dashboard</li>
                        <li>Review course syllabus and learning objectives</li>
                        <li>Set up your course materials and assignments</li>
                        <li>Prepare for student enrollment and course commencement</li>
                    </ul>
                </div>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                    Should you have any questions regarding this course assignment or need technical support, 
                    please do not hesitate to contact the Academic Affairs Department.
                </p>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0 0 0;">
                    We appreciate your dedication to academic excellence and look forward to your contributions to this course.
                </p>
            </div>
            
            <!-- Footer -->
            <div style="background: #f8f9fa; border-top: 1px solid #e9ecef; padding: 25px 30px; text-align: center;">
                <p style="color: #6c757d; margin: 0 0 10px 0; font-size: 14px;">Best regards,</p>
                <p style="color: #495057; margin: 0; font-weight: 600; font-size: 16px;">Academic Affairs Department</p>
                <p style="color: #6c757d; margin: 5px 0 0 0; font-size: 14px;">Course Management System</p>
                
                <div style="border-top: 1px solid #e9ecef; margin-top: 20px; padding-top: 15px;">
                    <p style="color: #868e96; margin: 0; font-size: 12px;">This is an automated notification. Please do not reply to this email.</p>
                </div>
            </div>
        </div>
        `
    };

    try {
        const result = await transporter.sendMail(mailOptions);
        console.log(`✅ Teacher assignment email sent to ${email} for course ${courseCode}`);
        res.json({ success: true, message: 'Teacher assignment email sent successfully', messageId: result.messageId });
    } catch (error) {
        console.error('❌ Teacher assignment email failed:', error);
        res.status(500).json({ success: false, message: 'Failed to send teacher assignment email' });
    }
});

// New Course Notification Email for Students - Professional Template
app.post('/send-new-course-notification', async (req, res) => {
    const { studentEmails, courseCode, courseName, teacherName, credits, department, adminName } = req.body;

    if (!studentEmails || !Array.isArray(studentEmails) || !courseCode || !courseName) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    let successCount = 0;
    let totalEmails = studentEmails.length;

    for (const email of studentEmails) {
        const mailOptions = {
            from: transporter.options.auth.user,
            to: email,
            subject: `📚 New Course Available - ${courseCode}: ${courseName}`,
            html: `
            <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 650px; margin: 0 auto; background: #ffffff; border: 1px solid #e1e5e9; border-radius: 12px; overflow: hidden;">
                <!-- Header -->
                <div style="background: linear-gradient(135deg, #28a745 0%, #20c997 100%); padding: 30px 20px; text-align: center;">
                    <h1 style="color: #ffffff; margin: 0; font-size: 28px; font-weight: 300;">📚 New Course Available!</h1>
                    <p style="color: #d1f2eb; margin: 8px 0 0 0; font-size: 16px;">Course Management System</p>
                </div>
                
                <!-- Main Content -->
                <div style="padding: 40px 30px;">
                    <h2 style="color: #2c3e50; margin: 0 0 20px 0; font-size: 24px; font-weight: 600;">Exciting News!</h2>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">Dear Student,</p>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">
                        We're pleased to announce that a new course has been added to our curriculum. This exciting addition 
                        expands your learning opportunities and provides you with more options to enhance your academic journey.
                    </p>
                    
                    <!-- Course Details Card -->
                    <div style="background: #f8fff9; border: 2px solid #28a745; border-radius: 10px; padding: 25px; margin: 25px 0;">
                        <h3 style="color: #28a745; margin: 0 0 15px 0; font-size: 20px; font-weight: 600;">📖 Course Information</h3>
                        <table style="width: 100%; border-collapse: collapse;">
                            <tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600; width: 140px;">Course Code:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseCode}</td>
                            </tr>
                            <tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Course Name:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseName}</td>
                            </tr>
                            ${teacherName ? `<tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Instructor:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">Professor ${teacherName}</td>
                            </tr>` : ''}
                            ${credits ? `<tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Credits:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${credits}</td>
                            </tr>` : ''}
                            ${department ? `<tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Department:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${department}</td>
                            </tr>` : ''}
                            <tr>
                                <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Added Date:</td>
                                <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${new Date().toLocaleDateString()}</td>
                            </tr>
                        </table>
                    </div>
                    
                    <!-- Next Steps -->
                    <div style="background: #e8f5e8; border-left: 4px solid #28a745; padding: 20px; margin: 25px 0; border-radius: 0 8px 8px 0;">
                        <h4 style="color: #2c3e50; margin: 0 0 15px 0; font-size: 18px;">🎯 What's Next?</h4>
                        <ul style="color: #34495e; margin: 0; padding-left: 20px; line-height: 1.8;">
                            <li>Log into the Course Management System to view detailed course information</li>
                            <li>Check course prerequisites and enrollment requirements</li>
                            <li>Review the course syllabus and learning objectives</li>
                            <li>Consider enrolling if the course aligns with your academic goals</li>
                        </ul>
                    </div>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                        Don't miss this opportunity to expand your knowledge and skills. We encourage you to explore 
                        this new course and consider how it might benefit your academic and career objectives.
                    </p>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0 0 0;">
                        Should you have any questions about this course or need assistance with enrollment, 
                        please don't hesitate to contact the Academic Affairs Department.
                    </p>
                </div>
                
                <!-- Footer -->
                <div style="background: #f8f9fa; border-top: 1px solid #e9ecef; padding: 25px 30px; text-align: center;">
                    <p style="color: #6c757d; margin: 0 0 10px 0; font-size: 14px;">Best regards,</p>
                    <p style="color: #495057; margin: 0; font-weight: 600; font-size: 16px;">Academic Affairs Department</p>
                    <p style="color: #6c757d; margin: 5px 0 0 0; font-size: 14px;">Course Management System</p>
                    
                    <div style="border-top: 1px solid #e9ecef; margin-top: 20px; padding-top: 15px;">
                        <p style="color: #868e96; margin: 0; font-size: 12px;">This is an automated notification. Please do not reply to this email.</p>
                    </div>
                </div>
            </div>
            `
        };

        try {
            await transporter.sendMail(mailOptions);
            successCount++;
            console.log(`✅ New course notification sent to ${email}`);
        } catch (error) {
            console.error(`❌ Failed to send new course notification to ${email}:`, error.message);
        }
    }

    if (successCount === totalEmails) {
        res.json({ success: true, message: `New course notifications sent to all ${totalEmails} students successfully` });
    } else if (successCount > 0) {
        res.json({ success: true, message: `New course notifications sent to ${successCount} out of ${totalEmails} students` });
    } else {
        res.status(500).json({ success: false, message: 'Failed to send new course notifications to any students' });
    }
});

// Teacher Removal Email - Professional Template
app.post('/send-teacher-removal', async (req, res) => {
    const { email, teacherName, courseCode, courseName, removalDate, adminName, newTeacherName, reason } = req.body;

    if (!email || !teacherName || !courseCode || !courseName) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    const mailOptions = {
        from: transporter.options.auth.user,
        to: email,
        subject: `Course Assignment Update - ${courseCode}`,
        html: `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 650px; margin: 0 auto; background: #ffffff; border: 1px solid #e1e5e9; border-radius: 12px; overflow: hidden;">
            <!-- Header -->
            <div style="background: linear-gradient(135deg, #dc3545 0%, #c82333 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: #ffffff; margin: 0; font-size: 28px; font-weight: 300;">Course Management System</h1>
                <p style="color: #ffe6e8; margin: 8px 0 0 0; font-size: 16px;">Academic Affairs Department</p>
            </div>
            
            <!-- Main Content -->
            <div style="padding: 40px 30px;">
                <h2 style="color: #2c3e50; margin: 0 0 20px 0; font-size: 24px; font-weight: 600;">Course Assignment Update</h2>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">Dear Professor ${teacherName},</p>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">
                    We would like to inform you of an important update regarding your course assignment. 
                    ${reason ? reason : 'Due to administrative changes, your assignment for the following course has been updated:'}
                </p>
                
                <!-- Course Details Card -->
                <div style="background: #fff5f5; border: 2px solid #dc3545; border-radius: 10px; padding: 25px; margin: 25px 0;">
                    <h3 style="color: #dc3545; margin: 0 0 15px 0; font-size: 20px; font-weight: 600;">📚 Course Information</h3>
                    <table style="width: 100%; border-collapse: collapse;">
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600; width: 140px;">Course Code:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseCode}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Course Name:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${courseName}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Update Date:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${removalDate || new Date().toLocaleDateString()}</td>
                        </tr>
                        <tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">Updated By:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">${adminName || 'Academic Administration'}</td>
                        </tr>
                        ${newTeacherName ? `<tr>
                            <td style="padding: 8px 15px 8px 0; color: #2c3e50; font-weight: 600;">New Instructor:</td>
                            <td style="padding: 8px 0; color: #34495e; font-weight: 500; font-size: 16px;">Professor ${newTeacherName}</td>
                        </tr>` : ''}
                    </table>
                </div>
                
                <!-- Status Update -->
                <div style="background: #fff3cd; border: 1px solid #ffeaa7; border-radius: 8px; padding: 20px; margin: 25px 0;">
                    <h4 style="color: #856404; margin: 0 0 10px 0; font-size: 18px;">📢 Assignment Status Update</h4>
                    <p style="color: #856404; margin: 0; font-size: 16px; line-height: 1.6;">
                        <strong>Your teaching assignment for ${courseCode} has been reassigned.</strong>
                        ${newTeacherName ? ` This course will now be handled by Professor ${newTeacherName}.` : ''}
                    </p>
                </div>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                    We sincerely appreciate your understanding regarding this administrative change. 
                    Your contributions to the academic program remain highly valued, and we look forward to 
                    your continued excellence in your other teaching assignments.
                </p>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                    If you have any questions or concerns about this change, please feel free to contact 
                    the Academic Affairs Department at your earliest convenience.
                </p>
                
                <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0 0 0;">
                    Thank you for your professionalism and dedication to our academic mission.
                </p>
            </div>
            
            <!-- Footer -->
            <div style="background: #f8f9fa; border-top: 1px solid #e9ecef; padding: 25px 30px; text-align: center;">
                <p style="color: #6c757d; margin: 0 0 10px 0; font-size: 14px;">Best regards,</p>
                <p style="color: #495057; margin: 0; font-weight: 600; font-size: 16px;">Academic Affairs Department</p>
                <p style="color: #6c757d; margin: 5px 0 0 0; font-size: 14px;">Course Management System</p>
                
                <div style="border-top: 1px solid #e9ecef; margin-top: 20px; padding-top: 15px;">
                    <p style="color: #868e96; margin: 0; font-size: 12px;">This is an automated notification. Please do not reply to this email.</p>
                </div>
            </div>
        </div>
        `
    };

    try {
        const result = await transporter.sendMail(mailOptions);
        console.log(`✅ Teacher removal email sent to ${email} for course ${courseCode}`);
        res.json({ success: true, message: 'Teacher removal email sent successfully', messageId: result.messageId });
    } catch (error) {
        console.error('❌ Teacher removal email failed:', error);
        res.status(500).json({ success: false, message: 'Failed to send teacher removal email' });
    }
});

// Regular Course Announcement Email
app.post('/send-course-announcement', async (req, res) => {
    const { studentEmails, teacherName, courseTitle, announcementTitle, announcementContent, announcementDate } = req.body;

    if (!studentEmails || !Array.isArray(studentEmails) || !teacherName || !courseTitle || !announcementTitle || !announcementContent) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    let successCount = 0;
    let totalEmails = studentEmails.length;

    for (const email of studentEmails) {
        const mailOptions = {
            from: transporter.options.auth.user,
            to: email,
            subject: `Course Announcement: ${announcementTitle} - ${courseTitle}`,
            html: `
            <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 650px; margin: 0 auto; background: #ffffff; border: 1px solid #e1e5e9; border-radius: 12px; overflow: hidden;">
                <!-- Header -->
                <div style="background: linear-gradient(135deg, #4a90e2 0%, #357abd 100%); padding: 30px 20px; text-align: center;">
                    <h1 style="color: #ffffff; margin: 0; font-size: 28px; font-weight: 300;">Course Announcement</h1>
                    <p style="color: #e8f2ff; margin: 8px 0 0 0; font-size: 16px;">${courseTitle}</p>
                </div>
                
                <!-- Main Content -->
                <div style="padding: 40px 30px;">
                    <h2 style="color: #2c3e50; margin: 0 0 20px 0; font-size: 24px; font-weight: 600;">${announcementTitle}</h2>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 25px 0;">Dear Student,</p>
                    
                    <!-- Announcement Content -->
                    <div style="background: #f8fbff; border: 1px solid #4a90e2; border-radius: 8px; padding: 25px; margin: 25px 0;">
                        <h4 style="color: #4a90e2; margin: 0 0 15px 0; font-size: 18px; font-weight: 600;">📢 Announcement Details:</h4>
                        <div style="color: #2c3e50; font-size: 16px; line-height: 1.8;">
                            ${announcementContent.replace(/\n/g, '<br>')}
                        </div>
                    </div>
                    
                    <!-- Course Info -->
                    <div style="background: #f8f9fa; border-left: 4px solid #4a90e2; padding: 20px; margin: 20px 0;">
                        <table style="width: 100%; border-collapse: collapse;">
                            <tr>
                                <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600; width: 120px;">Course:</td>
                                <td style="padding: 5px 0; color: #34495e; font-weight: 500;">${courseTitle}</td>
                            </tr>
                            <tr>
                                <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600;">Instructor:</td>
                                <td style="padding: 5px 0; color: #34495e; font-weight: 500;">Professor ${teacherName}</td>
                            </tr>
                            <tr>
                                <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600;">Date:</td>
                                <td style="padding: 5px 0; color: #34495e; font-weight: 500;">${announcementDate || new Date().toLocaleDateString()}</td>
                            </tr>
                        </table>
                    </div>
                    
                    <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                        If you have any questions about this announcement, please contact your instructor.
                    </p>
                </div>
                
                <!-- Footer -->
                <div style="background: #f8f9fa; border-top: 1px solid #e9ecef; padding: 25px 30px; text-align: center;">
                    <p style="color: #6c757d; margin: 0 0 10px 0; font-size: 14px;">Best regards,</p>
                    <p style="color: #495057; margin: 0; font-weight: 600; font-size: 16px;">Professor ${teacherName}</p>
                    <p style="color: #6c757d; margin: 5px 0 0 0; font-size: 14px;">Course Management System</p>
                    
                    <div style="border-top: 1px solid #e9ecef; margin-top: 20px; padding-top: 15px;">
                        <p style="color: #868e96; margin: 0; font-size: 12px;">This is an automated notification. Please do not reply to this email.</p>
                    </div>
                </div>
            </div>
            `
        };

        try {
            await transporter.sendMail(mailOptions);
            successCount++;
            console.log(`✅ Course announcement sent to ${email}`);
        } catch (error) {
            console.error(`❌ Failed to send course announcement to ${email}:`, error.message);
        }
    }

    if (successCount === totalEmails) {
        res.json({ success: true, message: `Course announcement sent to all ${totalEmails} students successfully` });
    } else if (successCount > 0) {
        res.json({ success: true, message: `Course announcement sent to ${successCount} out of ${totalEmails} students` });
    } else {
        res.status(500).json({ success: false, message: 'Failed to send course announcement to any students' });
    }
});

// Urgent Announcement Email - Course-based (gets students from database)
app.post('/send-urgent-announcement-by-course', async (req, res) => {
    const mysql = require('mysql2/promise');
    const { courseId, title, content, teacherName } = req.body;

    if (!courseId || !title || !content || !teacherName) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    try {
        console.log(`🚨 Processing urgent announcement for course: ${courseId}`);
        
        // Database connection configuration
        const dbConfig = {
            host: 'localhost',
            user: 'root',
            password: 'ilovemysql',
            database: 'course_management',
            connectTimeout: 10000,
            acquireTimeout: 10000,
            timeout: 10000
        };

        const connection = await mysql.createConnection(dbConfig);
        
        // Get enrolled students for the course
        console.log(`🔍 Querying database for students in course: ${courseId}`);
        const [studentRows] = await connection.execute(`
            SELECT DISTINCT u.email, u.full_name, u.id, e.course_id
            FROM users u 
            JOIN course_enrollments e ON u.id = e.student_id 
            WHERE e.course_id = ? 
            AND u.role = 'student' 
            AND u.status = 'approved'
        `, [courseId]);
        
        console.log(`📊 Database query result: Found ${studentRows.length} students`);
        if (studentRows.length > 0) {
            console.log(`👥 Students found:`, studentRows.map(s => `${s.full_name} (${s.email})`));
        }
        
        // Get course name
        const [courseRows] = await connection.execute('SELECT course_name FROM courses WHERE id = ?', [courseId]);
        const courseName = courseRows.length > 0 ? courseRows[0].course_name : courseId;
        
        await connection.end();
        
        if (studentRows.length === 0) {
            console.log(`⚠️ No enrolled students found for course: ${courseId}`);
            return res.json({ success: true, message: 'No enrolled students found for this course' });
        }

        console.log(`📧 Found ${studentRows.length} enrolled students for course: ${courseId}`);
        
        let successCount = 0;
        let totalEmails = studentRows.length;

        for (const student of studentRows) {
            const mailOptions = {
                from: transporter.options.auth.user,
                to: student.email,
                subject: `🚨 URGENT: ${title} - ${courseId}`,
                html: `
                <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 650px; margin: 0 auto; background: #ffffff; border: 2px solid #dc3545; border-radius: 12px; overflow: hidden;">
                    <!-- Urgent Header -->
                    <div style="background: linear-gradient(135deg, #dc3545 0%, #c82333 100%); padding: 30px 20px; text-align: center;">
                        <h1 style="color: #ffffff; margin: 0; font-size: 32px; font-weight: 600;">🚨 URGENT ANNOUNCEMENT</h1>
                        <p style="color: #ffe6e8; margin: 8px 0 0 0; font-size: 18px; font-weight: 500;">Course Management System</p>
                    </div>
                    
                    <!-- Main Content -->
                    <div style="padding: 30px;">
                        <div style="background: #fff5f5; border: 2px solid #dc3545; border-radius: 8px; padding: 20px; margin: 0 0 25px 0;">
                            <h2 style="color: #dc3545; margin: 0 0 15px 0; font-size: 24px; font-weight: 700; text-transform: uppercase;">⚠️ IMMEDIATE ATTENTION REQUIRED</h2>
                            <h3 style="color: #2c3e50; margin: 0; font-size: 20px; font-weight: 600;">${title}</h3>
                        </div>
                        
                        <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 0 0 20px 0;">Dear ${student.full_name},</p>
                        
                        <!-- Course Info -->
                        <div style="background: #f8f9fa; border-left: 4px solid #dc3545; padding: 20px; margin: 20px 0;">
                            <table style="width: 100%; border-collapse: collapse;">
                                <tr>
                                    <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600; width: 120px;">Course:</td>
                                    <td style="padding: 5px 0; color: #34495e; font-weight: 500;">${courseId} - ${courseName}</td>
                                </tr>
                                <tr>
                                    <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600;">Instructor:</td>
                                    <td style="padding: 5px 0; color: #34495e; font-weight: 500;">Professor ${teacherName}</td>
                                </tr>
                                <tr>
                                    <td style="padding: 5px 15px 5px 0; color: #2c3e50; font-weight: 600;">Date:</td>
                                    <td style="padding: 5px 0; color: #34495e; font-weight: 500;">${new Date().toLocaleDateString()}</td>
                                </tr>
                            </table>
                        </div>
                        
                        <!-- Announcement Content -->
                        <div style="background: #fff8f8; border: 1px solid #dc3545; border-radius: 8px; padding: 25px; margin: 25px 0;">
                            <h4 style="color: #dc3545; margin: 0 0 15px 0; font-size: 18px; font-weight: 600;">📢 Announcement Details:</h4>
                            <div style="color: #2c3e50; font-size: 16px; line-height: 1.8;">
                                ${content.replace(/\n/g, '<br>')}
                            </div>
                        </div>
                        
                        <!-- Action Required -->
                        <div style="background: #fff3cd; border: 1px solid #ffeaa7; border-radius: 8px; padding: 20px; margin: 25px 0;">
                            <h4 style="color: #856404; margin: 0 0 10px 0; font-size: 18px;">⚡ Action Required</h4>
                            <p style="color: #856404; margin: 0; font-size: 16px; line-height: 1.6;">
                                <strong>This is an urgent announcement that requires your immediate attention.</strong> 
                                Please review the information above carefully and take any necessary action as soon as possible.
                            </p>
                        </div>
                        
                        <p style="color: #34495e; font-size: 16px; line-height: 1.6; margin: 25px 0;">
                            If you have any questions or concerns about this announcement, please contact your instructor 
                            or the Academic Affairs Department immediately.
                        </p>
                    </div>
                    
                    <!-- Footer -->
                    <div style="background: #f8f9fa; border-top: 2px solid #dc3545; padding: 20px 30px; text-align: center;">
                        <p style="color: #dc3545; margin: 0; font-weight: 600; font-size: 16px;">URGENT - COURSE MANAGEMENT SYSTEM</p>
                        <p style="color: #6c757d; margin: 5px 0 0 0; font-size: 14px;">This message requires immediate attention</p>
                        
                        <div style="border-top: 1px solid #e9ecef; margin-top: 15px; padding-top: 15px;">
                            <p style="color: #868e96; margin: 0; font-size: 12px;">This is an automated urgent notification. Please do not reply to this email.</p>
                        </div>
                    </div>
                </div>
                `
            };

            try {
                await transporter.sendMail(mailOptions);
                successCount++;
                console.log(`✅ Urgent announcement sent to ${student.email} (${student.full_name})`);
            } catch (error) {
                console.error(`❌ Failed to send urgent announcement to ${student.email}:`, error.message);
            }
        }

        if (successCount === totalEmails) {
            res.json({ success: true, message: `Urgent announcement sent to all ${totalEmails} students successfully` });
        } else if (successCount > 0) {
            res.json({ success: true, message: `Urgent announcement sent to ${successCount} out of ${totalEmails} students` });
        } else {
            res.status(500).json({ success: false, message: 'Failed to send urgent announcement to any students' });
        }
        
    } catch (error) {
        console.error('❌ Database or email error:', error);
        res.status(500).json({ success: false, message: 'Failed to process urgent announcement' });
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
                    .status { color: #28a745; font-weight: bold; }
                </style>
            </head>
            <body>
                <h1>📧 Email Verification Server</h1>
                <div class="info">
                    <p class="status">✅ Server Status: RUNNING</p>
                    <p>Port: ${PORT}</p>
                    <p>Email account: ${transporter.options.auth.user}</p>
                </div>
                <h2>Available Endpoints:</h2>
                <div class="endpoint">
                    <strong>POST /send-email</strong> - Send verification email
                </div>
                <div class="endpoint">
                    <strong>POST /send-password-reset</strong> - Send password reset email
                </div>
                <div class="endpoint">
                    <strong>POST /send-approval-email</strong> - Send approval confirmation email
                </div>
                <div class="endpoint">
                    <strong>POST /send-teacher-assignment</strong> - Send teacher assignment notification email
                </div>
                <div class="endpoint">
                    <strong>POST /send-teacher-removal</strong> - Send teacher removal notification email
                </div>
                <div class="endpoint">
                    <strong>POST /send-course-announcement</strong> - Send regular course announcement to students
                </div>
                <div class="endpoint">
                    <strong>POST /send-urgent-announcement-by-course</strong> - Send urgent announcement to enrolled students
                </div>
            </body>
        </html>
    `);
});

// Start server
app.listen(PORT, () => {
    console.log('');
    console.log('🚀 ==========================================');
    console.log('📧 EMAIL VERIFICATION SERVER STARTED');
    console.log('🚀 ==========================================');
    console.log(`✅ Server running on: http://localhost:${PORT}`);
    console.log(`📬 Gmail account: ${transporter.options.auth.user}`);
    console.log('✅ Ready to send verification emails');
    console.log('🚀 ==========================================');
    console.log('');
});
