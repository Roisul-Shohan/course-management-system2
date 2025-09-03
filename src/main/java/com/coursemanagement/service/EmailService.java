package com.coursemanagement.service;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;
import java.util.Random;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class EmailService {
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "your-email@gmail.com"; // Configure this
    private static final String EMAIL_PASSWORD = "your-app-password"; // Configure this
    
    private Session session;
    
    public EmailService() {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        
        this.session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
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
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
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
}
