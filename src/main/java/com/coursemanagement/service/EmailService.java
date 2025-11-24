package com.coursemanagement.service;

import io.github.cdimascio.dotenv.Dotenv;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.List;
import java.util.Properties;
import java.util.Random;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class EmailService {
    private static final Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();
    private static final String SMTP_HOST = dotenv.get("SMTP_HOST", "smtp.gmail.com");
    private static final String SMTP_PORT = dotenv.get("SMTP_PORT", "587");
    private static final String EMAIL_USERNAME = dotenv.get("EMAIL_USERNAME", "coursemanagementsystem101@gmail.com");
    private static final String EMAIL_PASSWORD = dotenv.get("EMAIL_PASSWORD", "mowtrehlsdyymfve");

    private Session session;
    
    public EmailService() {
        Properties props = new Properties();
        
        // Gmail SMTP configuration
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.starttls.required", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.timeout", "30000");
        props.put("mail.smtp.connectiontimeout", "30000");
        props.put("mail.smtp.writetimeout", "30000");
        
        // SSL/TLS settings for Gmail
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.ssl.trust", SMTP_HOST);
        
        // Debug settings
        props.put("mail.debug", "false");
        
        this.session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
        
        // Enable debug mode for email troubleshooting
        session.setDebug(false); // Set to true for detailed SMTP debugging
        
        System.out.println("🔧 EmailService initialized");
        System.out.println("🔧 SMTP Host: " + SMTP_HOST + ":" + SMTP_PORT);
        System.out.println("🔧 Email Username: " + EMAIL_USERNAME);
        System.out.println("🔧 Password Length: " + (EMAIL_PASSWORD != null ? EMAIL_PASSWORD.length() : 0) + " chars");
    }
    
    public String generateVerificationCode() {
        Random random = new Random();
        return String.format("%06d", random.nextInt(1000000));
    }
    
    public boolean sendVerificationEmail(String toEmail, String fullName, String verificationCode) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Email Verification - Course Management System");
            
            String htmlContent = String.format(
                "<html><body>" +
                "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                "<h2 style='color: #2c3e50;'>Email Verification Required</h2>" +
                "<p>Dear %s,</p>" +
                "<p>Thank you for registering with our Course Management System. To complete your registration, please verify your email address using the verification code below:</p>" +
                "<div style='background-color: #f8f9fa; padding: 20px; text-align: center; margin: 20px 0;'>" +
                "<h1 style='color: #007bff; font-size: 32px; margin: 0;'>%s</h1>" +
                "</div>" +
                "<p>This verification code will expire in 15 minutes.</p>" +
                "<p>If you didn't create this account, please ignore this email.</p>" +
                "<p>Best regards,<br>Course Management System Team</p>" +
                "</div>" +
                "</body></html>",
                fullName, verificationCode
            );
            
            message.setContent(htmlContent, "text/html");
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean sendWelcomeEmail(String toEmail, String fullName, String role) {
        try {
            System.out.println("🔧 Attempting to send welcome email to: " + toEmail);
            
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Welcome to Course Management System - Account Approved!");
            
            String htmlContent = String.format(
                "<html><body>" +
                "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                "<h2 style='color: #28a745;'>Welcome to Course Management System!</h2>" +
                "<p>Dear %s,</p>" +
                "<p>Congratulations! Your account has been approved by our administrator.</p>" +
                "<div style='background-color: #d4edda; padding: 15px; border-left: 4px solid #28a745; margin: 20px 0;'>" +
                "<p><strong>Account Details:</strong></p>" +
                "<p>Role: %s</p>" +
                "<p>Status: Approved</p>" +
                "<p>Approval Date: %s</p>" +
                "</div>" +
                "<p>You can now log in to the system and access all features available for your role.</p>" +
                "<p>If you have any questions, please contact our support team.</p>" +
                "<p>Best regards,<br>Course Management System Team</p>" +
                "</div>" +
                "</body></html>",
                fullName, role, LocalDateTime.now().format(DateTimeFormatter.ofPattern("MMM dd, yyyy HH:mm"))
            );
            
            message.setContent(htmlContent, "text/html");
            
            System.out.println("🔧 Sending email via SMTP...");
            Transport.send(message);
            System.out.println("✅ Welcome email sent successfully to: " + toEmail);
            return true;
        } catch (MessagingException e) {
            System.err.println("❌ Failed to send welcome email to " + toEmail);
            System.err.println("❌ Error type: " + e.getClass().getSimpleName());
            System.err.println("❌ Error message: " + e.getMessage());
            if (e.getCause() != null) {
                System.err.println("❌ Root cause: " + e.getCause().getMessage());
            }
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            System.err.println("❌ Unexpected error sending welcome email to " + toEmail);
            System.err.println("❌ Error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean sendTeacherAssignmentNotification(String toEmail, String teacherName, String courseCode, String courseName) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Course Assignment Notification - " + courseCode);
            
            String htmlContent = String.format(
                "<html><body>" +
                "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                "<h2 style='color: #007bff;'>Course Assignment Notification</h2>" +
                "<p>Dear %s,</p>" +
                "<p>You have been assigned to teach the following course:</p>" +
                "<div style='background-color: #e3f2fd; padding: 15px; border-left: 4px solid #007bff; margin: 20px 0;'>" +
                "<p><strong>Course Code:</strong> %s</p>" +
                "<p><strong>Course Name:</strong> %s</p>" +
                "<p><strong>Assignment Date:</strong> %s</p>" +
                "</div>" +
                "<p>Please log in to the system to view course details and manage your course.</p>" +
                "<p>Best regards,<br>Course Management System Administration</p>" +
                "</div>" +
                "</body></html>",
                teacherName, courseCode, courseName, LocalDateTime.now().format(DateTimeFormatter.ofPattern("MMM dd, yyyy HH:mm"))
            );
            
            message.setContent(htmlContent, "text/html");
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean sendAnnouncementNotification(String toEmail, String studentName, String courseCode, 
                                              String courseName, String announcementTitle, String announcementContent) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Course Announcement - " + courseCode + ": " + announcementTitle);
            
            String htmlContent = String.format(
                "<html><body>" +
                "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                "<h2 style='color: #dc3545;'>Course Announcement</h2>" +
                "<p>Dear %s,</p>" +
                "<p>A new announcement has been posted for your course:</p>" +
                "<div style='background-color: #f8d7da; padding: 15px; border-left: 4px solid #dc3545; margin: 20px 0;'>" +
                "<p><strong>Course:</strong> %s - %s</p>" +
                "<p><strong>Title:</strong> %s</p>" +
                "</div>" +
                "<div style='background-color: #f8f9fa; padding: 15px; margin: 20px 0;'>" +
                "<p><strong>Announcement:</strong></p>" +
                "<p>%s</p>" +
                "</div>" +
                "<p>Please log in to the system for more details.</p>" +
                "<p>Best regards,<br>Course Management System</p>" +
                "</div>" +
                "</body></html>",
                studentName, courseCode, courseName, announcementTitle, announcementContent
            );
            
            message.setContent(htmlContent, "text/html");
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean sendPasswordResetEmail(String toEmail, String fullName, String resetCode) {
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("Password Reset - Course Management System");
            
            String htmlContent = String.format(
                "<html><body>" +
                "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                "<h2 style='color: #dc3545;'>Password Reset Request</h2>" +
                "<p>Dear %s,</p>" +
                "<p>You have requested to reset your password for your Course Management System account. Use the reset code below to complete the process:</p>" +
                "<div style='background-color: #f8d7da; padding: 20px; text-align: center; margin: 20px 0;'>" +
                "<h1 style='color: #dc3545; font-size: 32px; margin: 0;'>%s</h1>" +
                "</div>" +
                "<p>This reset code will expire in 15 minutes.</p>" +
                "<p>If you did not request this password reset, please ignore this email and your password will remain unchanged.</p>" +
                "<p>For your security, never share this reset code with anyone.</p>" +
                "<p>Best regards,<br>Course Management System Team</p>" +
                "</div>" +
                "</body></html>",
                fullName, resetCode
            );
            
            message.setContent(htmlContent, "text/html");
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean sendUrgentAnnouncementToStudents(List<String> studentEmails, String teacherName, 
                                                   String courseName, String announcementTitle, 
                                                   String announcementContent) {
        boolean allSuccess = true;
        
        for (String studentEmail : studentEmails) {
            try {
                Message message = new MimeMessage(session);
                message.setFrom(new InternetAddress(EMAIL_USERNAME));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(studentEmail));
                message.setSubject("🚨 URGENT - Course Announcement: " + announcementTitle);
                
                String htmlContent = String.format(
                    "<html><body>" +
                    "<div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;'>" +
                    "<div style='background-color: #dc3545; color: white; padding: 15px; text-align: center; margin-bottom: 20px;'>" +
                    "<h2 style='margin: 0; font-size: 24px;'>🚨 URGENT COURSE ANNOUNCEMENT</h2>" +
                    "</div>" +
                    "<p>Dear Student,</p>" +
                    "<p>You have received an <strong>urgent announcement</strong> from your instructor:</p>" +
                    "<div style='background-color: #f8d7da; padding: 15px; border-left: 4px solid #dc3545; margin: 20px 0;'>" +
                    "<p><strong>Course:</strong> %s</p>" +
                    "<p><strong>Instructor:</strong> %s</p>" +
                    "<p><strong>Title:</strong> %s</p>" +
                    "</div>" +
                    "<div style='background-color: #fff3cd; padding: 20px; border-left: 4px solid #ffc107; margin: 20px 0;'>" +
                    "<h3 style='color: #856404; margin-top: 0;'>Announcement Details:</h3>" +
                    "<p style='color: #856404;'>%s</p>" +
                    "</div>" +
                    "<p style='color: #dc3545; font-weight: bold;'>⚠️ Please take immediate note of this announcement.</p>" +
                    "<p>Please log in to the system for more details and updates.</p>" +
                    "<p>Best regards,<br>Course Management System</p>" +
                    "</div>" +
                    "</body></html>",
                    courseName, teacherName, announcementTitle, announcementContent
                );
                
                message.setContent(htmlContent, "text/html");
                Transport.send(message);
            } catch (MessagingException e) {
                e.printStackTrace();
                allSuccess = false;
            }
        }
        
        return allSuccess;
    }
    
    /**
     * Test email service connectivity
     */
    public boolean testEmailConnection() {
        try {
            System.out.println("🔧 Testing email service connectivity...");
            
            // Create a test message without sending
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, 
                InternetAddress.parse("test@example.com"));
            message.setSubject("Test Connection - Do Not Send");
            message.setText("This is a test message to verify SMTP configuration.");
            
            // Test SMTP connection without sending
            Transport transport = session.getTransport("smtp");
            transport.connect(SMTP_HOST, Integer.parseInt(SMTP_PORT), EMAIL_USERNAME, EMAIL_PASSWORD);
            transport.close();
            
            System.out.println("✅ Email service connection test successful!");
            return true;
        } catch (Exception e) {
            System.err.println("❌ Email service connection test failed: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}
