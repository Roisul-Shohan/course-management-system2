package com.coursemanagement.servlet;

import com.coursemanagement.dao.AnnouncementDAO;
import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.Announcement;
import com.coursemanagement.model.Course;
import com.coursemanagement.model.User;
import com.coursemanagement.service.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/api/announcements/*")
public class AnnouncementServlet extends HttpServlet {
    private AnnouncementDAO announcementDAO;
    private CourseDAO courseDAO;
    private UserDAO userDAO;
    private EmailService emailService;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        announcementDAO = new AnnouncementDAO();
        courseDAO = new CourseDAO();
        userDAO = new UserDAO();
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
            if ("/course".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                List<Announcement> announcements = announcementDAO.findByCourseId(courseId);
                response.getWriter().write(objectMapper.writeValueAsString(announcements));
            } else if ("/teacher".equals(pathInfo)) {
                String teacherId = request.getParameter("teacherId");
                List<Announcement> announcements = announcementDAO.findByTeacherId(teacherId);
                response.getWriter().write(objectMapper.writeValueAsString(announcements));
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
            if ("/create".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String teacherId = request.getParameter("teacherId");
                String title = request.getParameter("title");
                String content = request.getParameter("content");
                String priority = request.getParameter("priority");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                User teacher = userDAO.findById(Long.parseLong(teacherId));
                
                if (course != null && teacher != null) {
                    Announcement announcement = new Announcement(
                        courseId, course.getCourseName(), teacherId, 
                        teacher.getFullName(), title, content, priority
                    );
                    
                    announcementDAO.save(announcement);
                    
                    // Send notification emails to all enrolled students
                    for (String studentId : course.getEnrolledStudents()) {
                        User student = userDAO.findById(Long.parseLong(studentId));
                        if (student != null && "approved".equals(student.getStatus())) {
                            emailService.sendAnnouncementNotification(
                                student.getEmail(), student.getFullName(),
                                course.getCourseCode(), course.getCourseName(),
                                title, content
                            );
                        }
                    }
                    
                    announcement.setEmailSent(true);
                    announcementDAO.save(announcement);
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "Announcement created and notifications sent to enrolled students");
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
