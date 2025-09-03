package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.model.User;
import com.coursemanagement.model.Course;
import com.coursemanagement.service.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;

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
    private UserDAO userDAO;
    private CourseDAO courseDAO;
    private EmailService emailService;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        courseDAO = new CourseDAO();
        emailService = new EmailService();
        objectMapper = new ObjectMapper();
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
                response.getWriter().write(objectMapper.writeValueAsString(teachers));
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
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
                
                User user = userDAO.findById(Long.parseLong(userId));
                if (user != null && user.isEmailVerified()) {
                    user.setStatus("approved");
                    user.setApprovedBy(adminUsername);
                    user.setApprovedDate(LocalDateTime.now());
                    userDAO.save(user);
                    
                    // Send welcome email
                    emailService.sendWelcomeEmail(user.getEmail(), user.getFullName(), user.getRole());
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "User approved successfully and welcome email sent");
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "User not found or email not verified");
                }
            } else if ("/reject-user".equals(pathInfo)) {
                String userId = request.getParameter("userId");
                
                User user = userDAO.findById(Long.parseLong(userId));
                if (user != null) {
                    user.setStatus("rejected");
                    userDAO.save(user);
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "User rejected successfully");
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "User not found");
                }
            } else if ("/assign-teacher".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String teacherId = request.getParameter("teacherId");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                User teacher = userDAO.findById(Long.parseLong(teacherId));
                
                if (course != null && teacher != null && "teacher".equals(teacher.getRole())) {
                    course.setTeacherId(teacher.getId().toString());
                    course.setTeacherName(teacher.getFullName());
                    courseDAO.save(course);
                    
                    // Send assignment notification to teacher
                    emailService.sendTeacherAssignmentNotification(
                        teacher.getEmail(), teacher.getFullName(), 
                        course.getCourseCode(), course.getCourseName()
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
