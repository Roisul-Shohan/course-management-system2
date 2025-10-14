package com.coursemanagement.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.IOException;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Logger;
import java.util.logging.Level;

/**
 * Service class to send email notifications via Node.js email backend
 */
public class EmailNotificationService {
    private static final Logger LOGGER = Logger.getLogger(EmailNotificationService.class.getName());
    private static final String EMAIL_SERVICE_URL = "http://localhost:3001";
    private final ObjectMapper objectMapper;
    
    public EmailNotificationService() {
        this.objectMapper = new ObjectMapper();
    }
    
    /**
     * Send approval confirmation email to user when admin approves their registration
     */
    public boolean sendApprovalEmail(String email, String fullName, String courseTitle, String approvalDate) {
        try {
            System.out.println("📧 DEBUG: EmailNotificationService.sendApprovalEmail called");
            System.out.println("📧 DEBUG: Email: " + email);
            System.out.println("📧 DEBUG: Full Name: " + fullName);
            System.out.println("📧 DEBUG: Course Title: " + courseTitle);
            System.out.println("📧 DEBUG: Approval Date: " + approvalDate);
            
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("email", email);
            requestBody.put("fullName", fullName);
            requestBody.put("courseTitle", courseTitle);
            if (approvalDate != null) {
                requestBody.put("approvalDate", approvalDate);
            }
            
            System.out.println("📧 DEBUG: Request body prepared: " + requestBody);
            System.out.println("📧 DEBUG: Calling sendEmailRequest with endpoint: /send-approval-email");
            
            boolean result = sendEmailRequest("/send-approval-email", requestBody);
            System.out.println("📧 DEBUG: sendEmailRequest returned: " + result);
            return result;
        } catch (Exception e) {
            System.err.println("❌ DEBUG: Exception in sendApprovalEmail: " + e.getMessage());
            e.printStackTrace();
            LOGGER.log(Level.SEVERE, "Failed to send approval email", e);
            return false;
        }
    }
    
    /**
     * Send teacher assignment notification when admin assigns a teacher to a course
     */
    public boolean sendTeacherAssignmentEmail(String email, String teacherName, String courseTitle, 
                                            String assignedDate, String adminName) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("email", email);
            requestBody.put("teacherName", teacherName);
            requestBody.put("courseTitle", courseTitle);
            if (assignedDate != null) {
                requestBody.put("assignedDate", assignedDate);
            }
            if (adminName != null) {
                requestBody.put("adminName", adminName);
            }
            
            return sendEmailRequest("/send-teacher-assignment", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send teacher assignment email", e);
            return false;
        }
    }
    
    /**
     * Send course announcement to all enrolled students
     */
    public boolean sendCourseAnnouncement(List<String> studentEmails, String teacherName, String courseTitle,
                                        String announcementTitle, String announcementContent, String announcementDate) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("studentEmails", studentEmails);
            requestBody.put("teacherName", teacherName);
            requestBody.put("courseTitle", courseTitle);
            requestBody.put("announcementTitle", announcementTitle);
            requestBody.put("announcementContent", announcementContent);
            if (announcementDate != null) {
                requestBody.put("announcementDate", announcementDate);
            }
            
            return sendEmailRequest("/send-course-announcement", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send course announcement", e);
            return false;
        }
    }
    
    /**
     * Send urgent course announcement to all enrolled students with special styling
     */
    public boolean sendUrgentCourseAnnouncement(List<String> studentEmails, String teacherName, String courseTitle,
                                              String announcementTitle, String announcementContent, String announcementDate) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("studentEmails", studentEmails);
            requestBody.put("teacherName", teacherName);
            requestBody.put("courseTitle", courseTitle);
            requestBody.put("announcementTitle", announcementTitle);
            requestBody.put("announcementContent", announcementContent);
            if (announcementDate != null) {
                requestBody.put("announcementDate", announcementDate);
            }
            
            return sendEmailRequest("/send-urgent-announcement", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send urgent course announcement", e);
            return false;
        }
    }
    
    /**
     * Send verification email (existing functionality)
     */
    public boolean sendVerificationEmail(String email, String fullName, String verificationCode) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("email", email);
            requestBody.put("fullName", fullName);
            requestBody.put("verificationCode", verificationCode);
            
            return sendEmailRequest("/send-email", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send verification email", e);
            return false;
        }
    }
    
    /**
     * Send password reset email with reset code
     */
    public boolean sendPasswordResetEmail(String email, String fullName, String resetCode) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("email", email);
            requestBody.put("fullName", fullName);
            requestBody.put("resetCode", resetCode);
            
            return sendEmailRequest("/send-password-reset", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send password reset email", e);
            return false;
        }
    }
    
    /**
     * Generic method to send HTTP POST requests to the email service
     */
    private boolean sendEmailRequest(String endpoint, Map<String, Object> requestBody) throws IOException {
        System.out.println("🌍 DEBUG: sendEmailRequest called with endpoint: " + endpoint);
        System.out.println("🌍 DEBUG: Email service URL: " + EMAIL_SERVICE_URL);
        System.out.println("🌍 DEBUG: Full URL: " + EMAIL_SERVICE_URL + endpoint);
        
        URL url = new URL(EMAIL_SERVICE_URL + endpoint);
        HttpURLConnection connection = (HttpURLConnection) url.openConnection();
        
        try {
            System.out.println("🌍 DEBUG: Setting up HTTP connection...");
            // Set up the connection
            connection.setRequestMethod("POST");
            connection.setRequestProperty("Content-Type", "application/json");
            connection.setRequestProperty("Accept", "application/json");
            connection.setDoOutput(true);
            connection.setConnectTimeout(5000); // 5 seconds
            connection.setReadTimeout(10000); // 10 seconds
            
            // Send the request body
            String jsonBody = objectMapper.writeValueAsString(requestBody);
            System.out.println("🌍 DEBUG: JSON body: " + jsonBody);
            
            try (OutputStream os = connection.getOutputStream()) {
                byte[] input = jsonBody.getBytes(StandardCharsets.UTF_8);
                os.write(input, 0, input.length);
                System.out.println("🌍 DEBUG: Request body written to output stream");
            }
            
            System.out.println("🌍 DEBUG: Getting response code...");
            // Check the response
            int responseCode = connection.getResponseCode();
            System.out.println("🌍 DEBUG: Response code: " + responseCode);
            
            if (responseCode == HttpURLConnection.HTTP_OK) {
                System.out.println("✅ DEBUG: Email sent successfully via " + endpoint);
                LOGGER.info("Email sent successfully via " + endpoint);
                return true;
            } else {
                System.err.println("❌ DEBUG: Email service returned error code: " + responseCode + " for endpoint: " + endpoint);
                LOGGER.warning("Email service returned error code: " + responseCode + " for endpoint: " + endpoint);
                return false;
            }
            
        } catch (Exception e) {
            System.err.println("❌ DEBUG: Exception in sendEmailRequest: " + e.getMessage());
            e.printStackTrace();
            throw e;
        } finally {
            connection.disconnect();
        }
    }
    
    /**
     * Send new course creation notification to assigned teacher
     */
    public boolean sendNewCourseTeacherNotification(String email, String teacherName, String courseTitle, 
                                                   String courseCode, String createdDate, String adminName) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("email", email);
            requestBody.put("teacherName", teacherName);
            requestBody.put("courseTitle", courseTitle);
            requestBody.put("courseCode", courseCode);
            if (createdDate != null) {
                requestBody.put("createdDate", createdDate);
            }
            if (adminName != null) {
                requestBody.put("adminName", adminName);
            }
            
            return sendEmailRequest("/send-new-course-teacher-notification", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send new course teacher notification", e);
            return false;
        }
    }
    
    /**
     * Send new course notification to all approved students
     */
    public boolean sendNewCourseStudentNotification(List<String> studentEmails, String courseTitle, 
                                                   String courseCode, String teacherName, String createdDate, 
                                                   String adminName) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("studentEmails", studentEmails);
            requestBody.put("courseTitle", courseTitle);
            requestBody.put("courseCode", courseCode);
            requestBody.put("teacherName", teacherName);
            if (createdDate != null) {
                requestBody.put("createdDate", createdDate);
            }
            if (adminName != null) {
                requestBody.put("adminName", adminName);
            }
            
            return sendEmailRequest("/send-new-course-student-notification", requestBody);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Failed to send new course student notification", e);
            return false;
        }
    }
    
    /**
     * Send urgent announcement email to students enrolled in a course
     */
    public boolean sendUrgentAnnouncementEmail(String courseId, String title, String content, String teacherName) {
        try {
            System.out.println("📧 DEBUG: EmailNotificationService.sendUrgentAnnouncementEmail called");
            System.out.println("📧 DEBUG: Course ID: " + courseId);
            System.out.println("📧 DEBUG: Title: " + title);
            System.out.println("📧 DEBUG: Teacher Name: " + teacherName);
            
            // First get the list of enrolled student emails
            List<String> studentEmails = getStudentEmailsByCourseId(courseId);
            System.out.println("📧 DEBUG: Found " + studentEmails.size() + " student emails for course " + courseId);
            
            if (studentEmails.isEmpty()) {
                System.out.println("⚠️  No students enrolled in course " + courseId + ", skipping email notification");
                return true; // Consider it successful since there's nobody to notify
            }
            
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("courseId", courseId);
            requestBody.put("studentEmails", studentEmails);
            requestBody.put("title", title);
            requestBody.put("content", content);
            requestBody.put("teacherName", teacherName);
            
            System.out.println("📧 DEBUG: Request body prepared: " + requestBody);
            System.out.println("📧 DEBUG: Calling sendEmailRequest with endpoint: /send-urgent-announcement-by-course");
            
            boolean result = sendEmailRequest("/send-urgent-announcement-by-course", requestBody);
            System.out.println("📧 DEBUG: sendEmailRequest returned: " + result);
            return result;
        } catch (Exception e) {
            System.err.println("❌ DEBUG: Exception in sendUrgentAnnouncementEmail: " + e.getMessage());
            e.printStackTrace();
            LOGGER.log(Level.SEVERE, "Failed to send urgent announcement email", e);
            return false;
        }
    }
    
    /**
     * Get student email addresses for a specific course
     */
    private List<String> getStudentEmailsByCourseId(String courseId) {
        List<String> emails = new ArrayList<>();
        try {
            java.sql.Connection conn = com.coursemanagement.util.DatabaseConnection.getConnection();
            String sql = "SELECT u.email FROM users u " +
                        "JOIN course_enrollments e ON u.id = e.student_id " +
                        "WHERE e.course_id = ? AND e.status = 'active' AND u.role = 'STUDENT'";
            
            java.sql.PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setLong(1, Long.parseLong(courseId));
            java.sql.ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                emails.add(rs.getString("email"));
            }
            
            rs.close();
            stmt.close();
            conn.close();
            
        } catch (Exception e) {
            System.err.println("❌ Error fetching student emails for course " + courseId + ": " + e.getMessage());
            e.printStackTrace();
        }
        return emails;
    }
    
    /**
     * Check if email service is available
     */
    public boolean isEmailServiceAvailable() {
        try {
            URL url = new URL(EMAIL_SERVICE_URL);
            HttpURLConnection connection = (HttpURLConnection) url.openConnection();
            connection.setRequestMethod("GET");
            connection.setConnectTimeout(3000);
            connection.setReadTimeout(3000);
            
            int responseCode = connection.getResponseCode();
            connection.disconnect();
            
            return responseCode == HttpURLConnection.HTTP_OK;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Email service is not available", e);
            return false;
        }
    }
}
