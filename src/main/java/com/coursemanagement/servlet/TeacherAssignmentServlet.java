package com.coursemanagement.servlet;

import com.coursemanagement.dao.AssignmentDAO;
import com.coursemanagement.model.Assignment;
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
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@WebServlet("/api/assignments/*")
public class TeacherAssignmentServlet extends HttpServlet {
    private AssignmentDAO assignmentDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        assignmentDAO = new AssignmentDAO();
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
            List<Assignment> assignments = assignmentDAO.findByTeacherId(String.valueOf(user.getId()));
            String courseFilter = request.getParameter("courseId");
            if (courseFilter != null) {
                assignments = assignments.stream()
                    .filter(a -> courseFilter.equals(a.getCourseId()))
                    .collect(Collectors.toList());
            }
            
            // Ensure courseName is set if needed (fetch if null, but assume DAO sets it)
            assignments.forEach(a -> {
                if (a.getCourseName() == null || a.getCourseName().isEmpty()) {
                    // Default or fetch
                }
            });
            
            response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                "success", true,
                "assignments", assignments
            )));
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to load assignments\"}");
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
        String pathInfo = request.getPathInfo();

        if ("/create".equals(pathInfo)) {
            try {
                String courseId = request.getParameter("courseId");
                String title = request.getParameter("title");
                String description = request.getParameter("description");
                String dueDate = request.getParameter("dueDate");
                String submissionType = request.getParameter("submissionType");

                if (courseId == null || title == null || description == null || dueDate == null) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Missing required fields\"}");
                    return;
                }

                Assignment assignment = new Assignment();
                assignment.setCourseId(courseId);
                assignment.setTeacherId(String.valueOf(user.getId()));
                assignment.setTitle(title);
                assignment.setDescription(description);
                assignment.setDueDate(LocalDateTime.parse(dueDate));
                assignment.setMaxPoints(100);
                assignment.setSubmissionType(submissionType != null ? submissionType : "online");
                assignment.setCreatedDate(LocalDateTime.now());

                Assignment savedAssignment = assignmentDAO.save(assignment);

                String json = objectMapper.writeValueAsString(Map.of(
                    "success", true,
                    "message", "Assignment created successfully",
                    "assignment", savedAssignment
                ));
                response.getWriter().write(json);

            } catch (Exception e) {
                e.printStackTrace();
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.getWriter().write("{\"success\": false, \"message\": \"Failed to create assignment\"}");
            }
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
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid assignment ID\"}");
            return;
        }

        try {
            Long assignmentId = Long.parseLong(pathInfo.substring(1));
            boolean deleted = assignmentDAO.delete(assignmentId);

            if (deleted) {
                response.getWriter().write("{\"success\": true, \"message\": \"Assignment deleted successfully\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Assignment not found\"}");
            }
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid assignment ID format\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Failed to delete assignment\"}");
        }
    }
}
