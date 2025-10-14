package com.coursemanagement.servlet;

import com.coursemanagement.dao.ClassScheduleDAO;
import com.coursemanagement.model.ClassSchedule;
import com.coursemanagement.model.User;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import java.util.stream.Collectors;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/api/schedules/*")
public class TeacherScheduleServlet extends HttpServlet {
    private ClassScheduleDAO scheduleDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        scheduleDAO = new ClassScheduleDAO();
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
        
        if (!"TEACHER".equalsIgnoreCase(user.getRole())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"message\": \"Only teachers can access schedules\"}");
            return;
        }

        try {
            List<ClassSchedule> schedules = scheduleDAO.findByTeacherId(String.valueOf(user.getId()));
            String courseFilter = request.getParameter("courseId");
            if (courseFilter != null) {
                schedules = schedules.stream()
                    .filter(s -> courseFilter.equals(s.getCourseId().toString()))
                    .collect(Collectors.toList());
            }
            
            // Ensure courseName is set if needed
            schedules.forEach(s -> {
                if (s.getCourseName() == null || s.getCourseName().isEmpty()) {
                    // Default or fetch from course DAO if necessary
                }
            });
            
            response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                "success", true,
                "schedules", schedules
            )));
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to load schedules\"}");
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
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid schedule ID\"}");
            return;
        }

        try {
            Long scheduleId = Long.parseLong(pathInfo.substring(1));
            boolean deleted = scheduleDAO.delete(scheduleId);

            if (deleted) {
                response.getWriter().write("{\"success\": true, \"message\": \"Schedule deleted successfully\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Schedule not found\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid schedule ID format\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to delete schedule\"}");
        }
    }
}
