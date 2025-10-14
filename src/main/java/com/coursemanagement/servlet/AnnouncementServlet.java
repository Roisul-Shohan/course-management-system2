package com.coursemanagement.servlet;

import com.coursemanagement.dao.AnnouncementDAO;
import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.Announcement;
import com.coursemanagement.model.User;
import com.coursemanagement.service.EmailNotificationService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/api/announcements/*")
public class AnnouncementServlet extends HttpServlet {
    private AnnouncementDAO announcementDAO;
    private UserDAO userDAO;
    private EmailNotificationService emailService;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        announcementDAO = new AnnouncementDAO();
        userDAO = new UserDAO();
        emailService = new EmailNotificationService();
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        String pathInfo = request.getPathInfo();

        try {
            if ("/current".equals(pathInfo)) {
                // Get current user info
                String json = objectMapper.writeValueAsString(Map.of(
                    "success", true,
                    "userId", user.getId(),
                    "role", user.getRole(),
                    "fullName", user.getFullName()
                ));
                response.getWriter().write(json);
            } else if (pathInfo == null || pathInfo.equals("/")) {
                // Get announcements based on user type
                List<Announcement> announcements;
                if ("TEACHER".equalsIgnoreCase(user.getRole())) {
                    announcements = announcementDAO.findByTeacherId(String.valueOf(user.getId()));
                } else if ("STUDENT".equalsIgnoreCase(user.getRole())) {
                    announcements = announcementDAO.findByStudentEnrollment(String.valueOf(user.getId()));
                } else {
                    announcements = announcementDAO.findAll();
                }
                
                String json = objectMapper.writeValueAsString(Map.of(
                    "success", true,
                    "announcements", announcements
                ));
                response.getWriter().write(json);
            } else if (pathInfo.startsWith("/course/")) {
                // Get announcements for a specific course
                String courseId = pathInfo.substring("/course/".length());
                List<Announcement> announcements = announcementDAO.findByCourseId(courseId);
                
                String json = objectMapper.writeValueAsString(Map.of(
                    "success", true,
                    "announcements", announcements
                ));
                response.getWriter().write(json);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Internal server error\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        
        if (!"TEACHER".equalsIgnoreCase(user.getRole()) && !"ADMIN".equalsIgnoreCase(user.getRole())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"message\": \"Only teachers and admins can create announcements\"}");
            return;
        }

        try {
            // Handle both form data and JSON requests
            String courseId, title, content;
            Boolean isUrgent = false;
            Boolean sendEmail = false;
            
            String contentType = request.getContentType();
            if (contentType != null && contentType.contains("application/json")) {
                // Handle JSON request
                String requestBody = request.getReader().lines().collect(Collectors.joining());
                Map<String, Object> data = objectMapper.readValue(requestBody, Map.class);
                
                courseId = (String) data.get("courseId");
                title = (String) data.get("title");
                content = (String) data.get("content");
                isUrgent = (Boolean) data.get("isUrgent");
                sendEmail = (Boolean) data.get("sendEmail");
            } else {
                // Handle form data
                courseId = request.getParameter("courseId");
                title = request.getParameter("title");
                content = request.getParameter("content");
                String priority = request.getParameter("priority");
                isUrgent = "high".equals(priority);
                sendEmail = request.getParameter("sendEmail") != null;
                
                System.out.println("DEBUG: Form parameters - sendEmail: " + request.getParameter("sendEmail"));
            }
            
            if (courseId == null || title == null || content == null) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"success\": false, \"message\": \"Missing required fields\"}");
                return;
            }

            // Get course name for the announcement
            String courseName = "Unknown Course";
            try {
                com.coursemanagement.dao.CourseDAO courseDAO = new com.coursemanagement.dao.CourseDAO();
                com.coursemanagement.model.Course course = courseDAO.findById(Long.parseLong(courseId));
                if (course != null) {
                    courseName = course.getCourseName();
                    System.out.println("DEBUG AnnouncementServlet: Found course name '" + courseName + "' for ID: " + courseId);
                } else {
                    System.out.println("DEBUG AnnouncementServlet: Course not found for ID: " + courseId);
                }
            } catch (Exception e) {
                System.out.println("Warning: Could not fetch course name for ID: " + courseId + ", error: " + e.getMessage());
                e.printStackTrace();
            }
            
            Announcement announcement = new Announcement();
            announcement.setCourseId(courseId);
            announcement.setCourseName(courseName);
            announcement.setTeacherId(String.valueOf(user.getId())); // Use user ID, not username
            announcement.setTeacherName(user.getFullName());
            announcement.setTitle(title);
            announcement.setContent(content);
            String priority = (isUrgent != null && isUrgent) ? "high" : "medium";
            announcement.setPriority(priority);
            announcement.setUrgent(isUrgent != null ? isUrgent : false);
            announcement.setCreatedDate(LocalDateTime.now());

            System.out.println("DEBUG: Creating announcement - Course: " + courseId + ", Title: " + title + ", Urgent: " + announcement.isUrgent());

            Announcement savedAnnouncement = announcementDAO.save(announcement);

            // Send emails based on urgency and sendEmail flag
            if (announcement.isUrgent()) {
                System.out.println("DEBUG: Sending urgent announcement emails for course: " + courseId + ", urgent: " + announcement.isUrgent());
                emailService.sendUrgentAnnouncementEmail(courseId, title, content, user.getFullName());
            } else if (sendEmail) {
                System.out.println("DEBUG: Sending regular announcement emails for course: " + courseId + ", sendEmail: " + sendEmail);
                // Get the list of enrolled student emails
                List<String> studentEmails = getStudentEmailsByCourseId(courseId);
                if (!studentEmails.isEmpty()) {
                    emailService.sendCourseAnnouncement(studentEmails, user.getFullName(), courseName, title, content, announcement.getCreatedDate().toString());
                }
            }

            String json = objectMapper.writeValueAsString(Map.of(
                "success", true,
                "message", "Announcement created successfully",
                "announcement", savedAnnouncement
            ));
            response.getWriter().write(json);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to create announcement\"}");
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json");
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        String pathInfo = request.getPathInfo();

        if (pathInfo == null || !pathInfo.matches("/\\d+")) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid announcement ID\"}");
            return;
        }

        try {
            Long announcementId = Long.parseLong(pathInfo.substring(1));
            boolean deleted = announcementDAO.delete(announcementId);

            if (deleted) {
                response.getWriter().write("{\"success\": true, \"message\": \"Announcement deleted successfully\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Announcement not found\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid announcement ID format\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to delete announcement\"}");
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
}
