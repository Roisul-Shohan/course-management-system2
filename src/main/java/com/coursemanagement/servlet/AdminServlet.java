package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.model.User;
import com.coursemanagement.model.Course;
import com.coursemanagement.service.EmailService;
import com.coursemanagement.service.EmailNotificationService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/api/admin/*")
public class AdminServlet extends HttpServlet {
    private UserDAOMySQL userDAO;
    private CourseDAO courseDAO;
    private EmailService emailService;
    private EmailNotificationService emailNotificationService;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAOMySQL();
        courseDAO = new CourseDAO();
        emailService = new EmailService();
        emailNotificationService = new EmailNotificationService();
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
        
        // Test email service on startup
        System.out.println("🔧 AdminServlet initialized, testing email service...");
        boolean emailConnected = emailService.testEmailConnection();
        if (!emailConnected) {
            System.err.println("⚠️ Email service is not working - emails will fail to send but system will continue to function");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        
        try {
            if ("/pending-users".equals(pathInfo)) {
                List<User> pendingUsers = userDAO.findByStatus("pending");
                // Filter only email verified users
                pendingUsers.removeIf(user -> !user.isEmailVerified());
                response.getWriter().write(objectMapper.writeValueAsString(pendingUsers));
            } else if ("/all-users".equals(pathInfo)) {
                List<User> allUsers = userDAO.findAll();
                response.getWriter().write(objectMapper.writeValueAsString(allUsers));
            } else if ("/teachers".equals(pathInfo)) {
                List<User> teachers = userDAO.findByRole("teacher");
                // Filter only approved teachers
                teachers.removeIf(user -> !"approved".equals(user.getStatus()));
                response.getWriter().write(objectMapper.writeValueAsString(teachers));
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            try {
                Map<String, Object> errorMap = new HashMap<>();
                errorMap.put("error", e.getMessage());
                errorMap.put("type", e.getClass().getSimpleName());
                response.getWriter().write(objectMapper.writeValueAsString(errorMap));
            } catch (Exception ex) {
                response.getWriter().write("{\"error\":\"Internal server error\"}");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        Map<String, Object> responseMap = new HashMap<>();
        
        try {
            if ("/approve-user".equals(pathInfo)) {
                String userId = request.getParameter("userId");
                String adminUsername = request.getParameter("adminUsername");
                
                System.out.println("🔍 DEBUG: Starting user approval process...");
                System.out.println("🔍 DEBUG: User ID: " + userId);
                System.out.println("🔍 DEBUG: Admin: " + adminUsername);
                
                User user = userDAO.findById(Long.parseLong(userId));
                System.out.println("🔍 DEBUG: User found: " + (user != null));
                
                if (user != null) {
                    System.out.println("🔍 DEBUG: User details - Name: " + user.getFullName() + ", Email: " + user.getEmail());
                    System.out.println("🔍 DEBUG: Email verified: " + user.isEmailVerified());
                }
                
                if (user != null && user.isEmailVerified()) {
                    System.out.println("🚀 DEBUG: User is valid and email verified, proceeding with approval...");
                    
                    user.setStatus("approved");
                    user.setApprovedBy(adminUsername);
                    user.setApprovedDate(LocalDateTime.now());
                    userDAO.save(user);
                    
                    System.out.println("🚀 DEBUG: User status updated to approved in database");
                    
                    // Send welcome email using Node.js EmailNotificationService
                    System.out.println("📧 DEBUG: Attempting to send welcome email via Node.js service...");
                    System.out.println("📧 DEBUG: Email address: " + user.getEmail());
                    System.out.println("📧 DEBUG: User name: " + user.getFullName());
                    
                    boolean emailSent = false;
                    try {
                        System.out.println("📧 DEBUG: Calling emailNotificationService.sendApprovalEmail...");
                        emailSent = emailNotificationService.sendApprovalEmail(
                            user.getEmail(), 
                            user.getFullName(), 
                            null, // courseTitle not needed
                            LocalDateTime.now().toString()
                        );
                        System.out.println("📧 DEBUG: Email service returned: " + emailSent);
                    } catch (Exception emailError) {
                        System.err.println("❌ DEBUG: Email sending failed with exception!");
                        System.err.println("❌ DEBUG: Exception type: " + emailError.getClass().getSimpleName());
                        System.err.println("❌ DEBUG: Exception message: " + emailError.getMessage());
                        emailError.printStackTrace();
                    }
                    
                    responseMap.put("success", true);
                    if (emailSent) {
                        System.out.println("✅ DEBUG: Email sent successfully!");
                        responseMap.put("message", "User approved successfully and welcome email sent");
                    } else {
                        System.err.println("⚠️ DEBUG: Email failed to send!");
                        responseMap.put("message", "User approved successfully (welcome email failed to send)");
                    }
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "User not found or email not verified");
                }
            } else if ("/reject-user".equals(pathInfo)) {
                String userId = request.getParameter("userId");
                
                User user = userDAO.findById(Long.parseLong(userId));
                if (user != null) {
                    // Delete the user from database instead of marking as rejected
                    boolean deleted = userDAO.delete(Long.parseLong(userId));
                    
                    if (deleted) {
                        responseMap.put("success", true);
                        responseMap.put("message", "User rejected and removed from system");
                    } else {
                        responseMap.put("success", false);
                        responseMap.put("message", "Failed to remove user from system");
                    }
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "User not found");
                }
            } else if ("/assign-teacher".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String teacherId = request.getParameter("teacherId");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                User teacher = userDAO.findById(Long.parseLong(teacherId));
                
                if (course != null && teacher != null && "teacher".equalsIgnoreCase(teacher.getRole())) {
                    course.setTeacherId(teacher.getId().toString());
                    course.setTeacherName(teacher.getFullName());
                    courseDAO.save(course);
                    
                    // Send teacher assignment notification using Java EmailService
                    emailService.sendTeacherAssignmentNotification(
                        teacher.getEmail(), 
                        teacher.getFullName(), 
                        course.getCourseCode(),
                        course.getCourseName()
                    );
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "Teacher assigned successfully and notification sent");
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "Course or teacher not found");
                }
            }
            
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
            
        } catch (Exception e) {
            e.printStackTrace();
            responseMap.put("success", false);
            responseMap.put("message", "Internal server error");
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
        }
    }
}
