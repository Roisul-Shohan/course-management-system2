package com.coursemanagement.servlet;

import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.Course;
import com.coursemanagement.model.User;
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

@WebServlet("/api/courses/*")
public class CourseServlet extends HttpServlet {
    private CourseDAO courseDAO;
    private UserDAO userDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        courseDAO = new CourseDAO();
        userDAO = new UserDAO();
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        
        try {
            if ("/all".equals(pathInfo)) {
                List<Course> courses = courseDAO.findAll();
                response.getWriter().write(objectMapper.writeValueAsString(courses));
            } else if ("/teacher".equals(pathInfo)) {
                String teacherId = request.getParameter("teacherId");
                List<Course> courses = courseDAO.findByTeacherId(teacherId);
                response.getWriter().write(objectMapper.writeValueAsString(courses));
            } else if ("/student".equals(pathInfo)) {
                String studentId = request.getParameter("studentId");
                List<Course> courses = courseDAO.findByStudentId(studentId);
                response.getWriter().write(objectMapper.writeValueAsString(courses));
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
                String courseCode = request.getParameter("courseCode");
                String courseName = request.getParameter("courseName");
                String description = request.getParameter("description");
                String department = request.getParameter("department");
                int credits = Integer.parseInt(request.getParameter("credits"));
                int maxStudents = Integer.parseInt(request.getParameter("maxStudents"));
                
                Course course = new Course(courseCode, courseName, description, department, credits, maxStudents);
                courseDAO.save(course);
                
                responseMap.put("success", true);
                responseMap.put("message", "Course created successfully");
                responseMap.put("courseId", course.getId());
                
            } else if ("/enroll".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String studentId = request.getParameter("studentId");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                User student = userDAO.findById(Long.parseLong(studentId));
                
                if (course != null && student != null && "student".equals(student.getRole()) && "approved".equals(student.getStatus())) {
                    if (course.getEnrolledStudents().size() < course.getMaxStudents()) {
                        if (!course.getEnrolledStudents().contains(studentId)) {
                            course.getEnrolledStudents().add(studentId);
                            courseDAO.save(course);
                            
                            responseMap.put("success", true);
                            responseMap.put("message", "Successfully enrolled in course");
                        } else {
                            responseMap.put("success", false);
                            responseMap.put("message", "Already enrolled in this course");
                        }
                    } else {
                        responseMap.put("success", false);
                        responseMap.put("message", "Course is full");
                    }
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "Course or student not found, or student not approved");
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
