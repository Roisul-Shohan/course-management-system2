package com.coursemanagement.servlet;

import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.dao.AnnouncementDAO;
import com.coursemanagement.model.Course;
import com.coursemanagement.model.User;
import com.coursemanagement.model.Announcement;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.coursemanagement.util.DatabaseConnection;

@WebServlet("/api/student/*")
@javax.servlet.annotation.MultipartConfig(fileSizeThreshold = 1024 * 1024, // 1 MB
        maxFileSize = 1024 * 1024 * 5, // 5 MB (to handle large base64 encoding)
        maxRequestSize = 1024 * 1024 * 6 // 6 MB
)
public class StudentServlet extends HttpServlet {
    private CourseDAO courseDAO;
    private UserDAO userDAO;
    private AnnouncementDAO announcementDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        courseDAO = new CourseDAO();
        userDAO = new UserDAO();
        announcementDAO = new AnnouncementDAO();
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            System.out.println("DEBUG: StudentServlet - No session or user");
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        System.out.println("DEBUG: StudentServlet - User from session: "
                + (user != null ? user.getUsername() + " (" + user.getRole() + ")" : "null"));

        if (!"student".equalsIgnoreCase(user.getRole())) {
            System.out.println("DEBUG: StudentServlet - Access denied for user: "
                    + (user != null ? user.getUsername() + " (" + user.getRole() + ")" : "null"));
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter()
                    .write("{\"success\": false, \"message\": \"Access denied - Student access required\"}");
            return;
        }

        String pathInfo = request.getPathInfo();

        try {
            if ("/enrolled-courses".equals(pathInfo)) {
                List<Course> enrolledCourses = getEnrolledCourses(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "courses", enrolledCourses));
                response.getWriter().write(json);
            } else if ("/available-courses".equals(pathInfo)) {
                List<Course> availableCourses = getAvailableCourses(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "courses", availableCourses));
                response.getWriter().write(json);
            } else if ("/announcements".equals(pathInfo)) {
                // Get student ID from username first
                Long studentId = null;
                try (Connection conn = DatabaseConnection.getConnection()) {
                    String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'student'";
                    PreparedStatement pstmt = conn.prepareStatement(getUserIdSql);
                    pstmt.setString(1, user.getUsername());
                    ResultSet rs = pstmt.executeQuery();
                    if (rs.next()) {
                        studentId = rs.getLong("id");
                    }
                }

                List<Announcement> announcements = new ArrayList<>();
                if (studentId != null) {
                    announcements = announcementDAO.findByStudentEnrollment(String.valueOf(studentId));
                }

                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "announcements", announcements));
                response.getWriter().write(json);
            } else if ("/dashboard-stats".equals(pathInfo)) {
                Map<String, Object> stats = getDashboardStats(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "stats", stats));
                response.getWriter().write(json);
            } else if ("/assignments".equals(pathInfo)) {
                List<Map<String, Object>> assignments = getStudentAssignments(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "assignments", assignments));
                response.getWriter().write(json);
            } else if ("/grades".equals(pathInfo)) {
                List<Map<String, Object>> grades = getStudentGrades(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "grades", grades));
                response.getWriter().write(json);
            } else if ("/office-hours".equals(pathInfo)) {
                List<Map<String, Object>> officeHours = getTeacherOfficeHours(user.getUsername());
                String json = objectMapper.writeValueAsString(Map.of(
                        "success", true,
                        "officeHours", officeHours));
                response.getWriter().write(json);
            } else if ("/profile".equals(pathInfo)) {
                // Handle both GET and POST requests
                if ("POST".equals(request.getMethod())) {
                    // Handle profile update - read JSON from request body
                    try {
                        StringBuilder jsonBuffer = new StringBuilder();
                        String line;
                        try (java.io.BufferedReader reader = request.getReader()) {
                            while ((line = reader.readLine()) != null) {
                                jsonBuffer.append(line);
                            }
                        }

                        Map<String, Object> requestData = objectMapper.readValue(jsonBuffer.toString(), Map.class);
                        String fullName = (String) requestData.get("fullName");
                        String email = (String) requestData.get("email");
                        String phone = (String) requestData.get("phone");
                        String department = (String) requestData.get("department");

                        if (fullName == null || email == null) {
                            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                            response.getWriter()
                                    .write("{\"success\": false, \"message\": \"Full name and email are required\"}");
                            return;
                        }

                        boolean success = updateUserProfile(user.getUsername(), fullName, email, phone, department);
                        String message = success ? "Profile updated successfully" : "Failed to update profile";
                        response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                                "success", success,
                                "message", message)));
                    } catch (Exception e) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write("{\"success\": false, \"message\": \"Invalid request format\"}");
                    }
                } else {
                    // Handle GET request for profile data
                    User profileUser = getUserProfile(user.getUsername());
                    if (profileUser != null) {
                        // Debug logging
                        System.out.println("DEBUG: Returning profile for user " + user.getUsername());
                        System.out.println(
                                "DEBUG: Profile picture in response: " + (profileUser.getProfilePicture() != null
                                        ? "present (" + profileUser.getProfilePicture().length() + " chars)"
                                        : "null"));

                        String json = objectMapper.writeValueAsString(Map.of(
                                "success", true,
                                "user", profileUser));
                        response.getWriter().write(json);
                    } else {
                        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                        response.getWriter().write("{\"success\": false, \"message\": \"Profile not found\"}");
                    }
                }
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Endpoint not found\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Internal server error\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (!"student".equalsIgnoreCase(user.getRole())) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
            return;
        }

        String pathInfo = request.getPathInfo();

        try {
            if ("/enroll".equals(pathInfo)) {
                String courseCode = request.getParameter("courseCode");
                if (courseCode == null) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Course code is required\"}");
                    return;
                }

                System.out.println(
                        "DEBUG: Student " + user.getUsername() + " attempting to enroll in course " + courseCode);
                Map<String, Object> enrollmentResult = enrollInCourseDetailed(user.getUsername(), courseCode);
                response.getWriter().write(objectMapper.writeValueAsString(enrollmentResult));
            } else if ("/drop".equals(pathInfo)) {
                String courseCode = request.getParameter("courseCode");
                if (courseCode == null) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Course code is required\"}");
                    return;
                }

                boolean success = dropCourse(user.getUsername(), courseCode);
                String message = success ? "Successfully dropped course" : "Failed to drop course";
                response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                        "success", success,
                        "message", message)));
            } else if ("/profile".equals(pathInfo)) {
                // Handle profile update - read JSON from request body
                try {
                    StringBuilder jsonBuffer = new StringBuilder();
                    String line;
                    try (java.io.BufferedReader reader = request.getReader()) {
                        while ((line = reader.readLine()) != null) {
                            jsonBuffer.append(line);
                        }
                    }

                    if (jsonBuffer.length() > 0) {
                        // Parse JSON request body
                        Map<String, Object> requestData = objectMapper.readValue(jsonBuffer.toString(), Map.class);
                        String fullName = (String) requestData.get("fullName");
                        String email = (String) requestData.get("email");
                        String phone = (String) requestData.get("phone");
                        String department = (String) requestData.get("department");

                        if (fullName == null || email == null) {
                            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                            response.getWriter()
                                    .write("{\"success\": false, \"message\": \"Full name and email are required\"}");
                            return;
                        }

                        boolean success = updateUserProfile(user.getUsername(), fullName, email, phone, department);
                        String message = success ? "Profile updated successfully" : "Failed to update profile";
                        response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                                "success", success,
                                "message", message)));
                    } else {
                        // Handle GET request for profile data
                        User profileUser = getUserProfile(user.getUsername());
                        if (profileUser != null) {
                            String json = objectMapper.writeValueAsString(Map.of(
                                    "success", true,
                                    "user", profileUser));
                            response.getWriter().write(json);
                        } else {
                            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                            response.getWriter().write("{\"success\": false, \"message\": \"Profile not found\"}");
                        }
                    }
                } catch (Exception e) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Invalid request format\"}");
                }
            } else if ("/change-password".equals(pathInfo)) {
                // Handle password change - read JSON from request body
                try {
                    StringBuilder jsonBuffer = new StringBuilder();
                    String line;
                    try (java.io.BufferedReader reader = request.getReader()) {
                        while ((line = reader.readLine()) != null) {
                            jsonBuffer.append(line);
                        }
                    }

                    Map<String, Object> requestData = objectMapper.readValue(jsonBuffer.toString(), Map.class);
                    String currentPassword = (String) requestData.get("currentPassword");
                    String newPassword = (String) requestData.get("newPassword");

                    if (currentPassword == null || newPassword == null) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write(
                                "{\"success\": false, \"message\": \"Current password and new password are required\"}");
                        return;
                    }

                    Map<String, Object> result = changeUserPassword(user.getUsername(), currentPassword, newPassword);
                    response.getWriter().write(objectMapper.writeValueAsString(result));
                } catch (Exception e) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Invalid request format\"}");
                }
            } else if ("/upload-profile-picture".equals(pathInfo)) {
                // Handle profile picture upload
                try {
                    String profilePictureUrl = request.getParameter("profilePictureUrl");
                    if (profilePictureUrl == null || profilePictureUrl.trim().isEmpty()) {
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter()
                                .write("{\"success\": false, \"message\": \"Profile picture URL is required\"}");
                        return;
                    }

                    // Update profile picture in database
                    boolean success = updateProfilePicture(user.getUsername(), profilePictureUrl);
                    String message = success ? "Profile picture updated successfully"
                            : "Failed to update profile picture";

                    response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                            "success", success,
                            "message", message)));
                } catch (Exception e) {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter().write("{\"success\": false, \"message\": \"Invalid request format\"}");
                }
            } else if ("/upload-profile-picture-file".equals(pathInfo)) {
                // Handle actual file upload for profile pictures
                try {
                    // Handle multipart form data
                    String imageData = null;
                    String fileName = null;
                    String fileType = null;

                    System.out.println("DEBUG: Content-Type: " + request.getContentType());

                    // Check if it's multipart data
                    if (request.getContentType() != null && request.getContentType().contains("multipart/form-data")) {
                        System.out.println("DEBUG: Handling as multipart form data");
                        // Handle as multipart
                        java.util.Collection<javax.servlet.http.Part> parts = request.getParts();
                        System.out.println("DEBUG: Number of parts: " + parts.size());

                        for (javax.servlet.http.Part part : parts) {
                            String fieldName = part.getName();
                            String partContent = new String(part.getInputStream().readAllBytes(),
                                    java.nio.charset.StandardCharsets.UTF_8);
                            System.out.println(
                                    "DEBUG: Part name: " + fieldName + ", content length: " + partContent.length());

                            if ("imageData".equals(fieldName)) {
                                imageData = partContent;
                                System.out.println("DEBUG: Found imageData, starts with: "
                                        + (imageData != null ? imageData.substring(0, Math.min(50, imageData.length()))
                                                : "null"));
                            } else if ("fileName".equals(fieldName)) {
                                fileName = partContent;
                            } else if ("fileType".equals(fieldName)) {
                                fileType = partContent;
                            }
                        }
                    } else {
                        System.out.println("DEBUG: Handling as regular parameters");
                        // Handle as regular parameters
                        imageData = request.getParameter("imageData");
                        fileName = request.getParameter("fileName");
                        fileType = request.getParameter("fileType");
                    }

                    System.out.println(
                            "DEBUG: Final - imageData length: " + (imageData != null ? imageData.length() : "null"));
                    System.out.println("DEBUG: Final - fileName: " + fileName);
                    System.out.println("DEBUG: Final - fileType: " + fileType);

                    if (imageData == null || imageData.trim().isEmpty()) {
                        System.out.println("DEBUG: No image data provided");
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write("{\"success\": false, \"message\": \"No image data provided\"}");
                        return;
                    }

                    // Validate image data format
                    if (!imageData.startsWith("data:image/")) {
                        System.out.println("DEBUG: Invalid image data format: "
                                + imageData.substring(0, Math.min(50, imageData.length())));
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        response.getWriter().write("{\"success\": false, \"message\": \"Invalid image data format\"}");
                        return;
                    }

                    // Update profile picture in database
                    boolean success = updateProfilePicture(user.getUsername(), imageData);
                    String message = success ? "Profile picture uploaded successfully!"
                            : "Failed to upload profile picture";

                    System.out.println("DEBUG: Profile picture upload result: " + success);

                    response.getWriter().write(objectMapper.writeValueAsString(Map.of(
                            "success", success,
                            "message", message)));
                } catch (Exception e) {
                    System.err.println("ERROR: File upload failed: " + e.getMessage());
                    e.printStackTrace();
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    response.getWriter()
                            .write("{\"success\": false, \"message\": \"File upload failed: " + e.getMessage() + "\"}");
                }
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Endpoint not found\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"Internal server error\"}");
        }
    }

    private List<Course> getEnrolledCourses(String studentUsername) throws SQLException {
        List<Course> courses = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            // First get the student's user ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            PreparedStatement userStmt = conn.prepareStatement(getUserIdSql);
            userStmt.setString(1, studentUsername);
            ResultSet userRs = userStmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            userStmt.close();

            if (studentId == null) {
                return courses; // Student not found
            }

            String sql = "SELECT c.* FROM courses c " +
                    "JOIN course_enrollments e ON c.id = e.course_id " +
                    "WHERE e.student_id = ? AND e.status = 'active'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Course course = mapResultSetToCourse(rs);
                courses.add(course);
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
        return courses;
    }

    private List<Course> getAvailableCourses(String studentUsername) throws SQLException {
        List<Course> courses = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            // First get the student's user ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            PreparedStatement userStmt = conn.prepareStatement(getUserIdSql);
            userStmt.setString(1, studentUsername);
            ResultSet userRs = userStmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            userStmt.close();

            if (studentId == null) {
                return courses; // Student not found
            }

            String sql = "SELECT c.* FROM courses c " +
                    "LEFT JOIN course_enrollments e ON c.id = e.course_id AND e.student_id = ? AND e.status = 'active' "
                    +
                    "WHERE e.student_id IS NULL";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Course course = mapResultSetToCourse(rs);
                courses.add(course);
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
        return courses;
    }

    private boolean enrollInCourse(String studentUsername, String courseCode) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                return false; // Student not found
            }

            // Get course ID from course code
            String getCourseIdSql = "SELECT id FROM courses WHERE course_code = ?";
            pstmt = conn.prepareStatement(getCourseIdSql);
            pstmt.setString(1, courseCode);
            ResultSet courseRs = pstmt.executeQuery();

            Long courseId = null;
            if (courseRs.next()) {
                courseId = courseRs.getLong("id");
            }
            courseRs.close();
            pstmt.close();

            if (courseId == null) {
                return false; // Course not found
            }

            // Use CourseDAO method for enrollment
            return courseDAO.enrollStudent(courseId, studentId);
        } finally {
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    private Map<String, Object> enrollInCourseDetailed(String studentUsername, String courseCode) {
        Map<String, Object> result = new HashMap<>();

        try {
            Connection conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id, full_name FROM users WHERE username = ? AND role = 'STUDENT'";
            PreparedStatement userStmt = conn.prepareStatement(getUserIdSql);
            userStmt.setString(1, studentUsername);
            ResultSet userRs = userStmt.executeQuery();

            Long studentId = null;
            String studentName = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
                studentName = userRs.getString("full_name");
            }
            userRs.close();
            userStmt.close();

            if (studentId == null) {
                result.put("success", false);
                result.put("message", "Student not found");
                conn.close();
                return result;
            }

            // Get course ID from course code
            String getCourseIdSql = "SELECT id, course_name, max_students FROM courses WHERE course_code = ?";
            PreparedStatement courseStmt = conn.prepareStatement(getCourseIdSql);
            courseStmt.setString(1, courseCode);
            ResultSet courseRs = courseStmt.executeQuery();

            Long courseId = null;
            String courseName = null;
            int maxStudents = 0;
            if (courseRs.next()) {
                courseId = courseRs.getLong("id");
                courseName = courseRs.getString("course_name");
                maxStudents = courseRs.getInt("max_students");
            }
            courseRs.close();
            courseStmt.close();

            if (courseId == null) {
                result.put("success", false);
                result.put("message", "Course '" + courseCode + "' not found");
                conn.close();
                return result;
            }

            System.out.println("DEBUG: Found student " + studentName + " (ID: " + studentId + ") and course "
                    + courseName + " (ID: " + courseId + ")");

            // Check if already enrolled
            boolean alreadyEnrolled = courseDAO.isStudentEnrolled(courseId, studentId);
            if (alreadyEnrolled) {
                result.put("success", false);
                result.put("message", "You are already enrolled in course '" + courseCode + " - " + courseName + "'");
                System.out.println("DEBUG: Student is already enrolled");
                conn.close();
                return result;
            }

            // Check if course is full
            int currentEnrollments = courseDAO.getEnrolledStudentCount(courseId);
            if (currentEnrollments >= maxStudents) {
                result.put("success", false);
                result.put("message", "Course '" + courseCode + " - " + courseName + "' is full (" + currentEnrollments
                        + "/" + maxStudents + ")");
                System.out.println("DEBUG: Course is full");
                conn.close();
                return result;
            }

            // Attempt enrollment
            boolean enrolled = courseDAO.enrollStudent(courseId, studentId);
            if (enrolled) {
                result.put("success", true);
                result.put("message", "Successfully enrolled in course '" + courseCode + " - " + courseName + "'");
                System.out.println("DEBUG: Successfully enrolled student " + studentName + " in course " + courseName);
            } else {
                // Double-check if student is now enrolled after the attempt
                boolean nowEnrolled = courseDAO.isStudentEnrolled(courseId, studentId);
                if (nowEnrolled) {
                    result.put("success", false);
                    result.put("message",
                            "You are already enrolled in course '" + courseCode + " - " + courseName + "'");
                    System.out.println("DEBUG: Student was already enrolled in the course");
                } else {
                    result.put("success", false);
                    result.put("message", "Failed to enroll in course. Please try again.");
                    System.err.println("DEBUG: CourseDAO.enrollStudent returned false and student is not enrolled");
                }
            }

            conn.close();
            return result;

        } catch (SQLException e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Database error occurred. Please try again later.");
            System.err.println("DEBUG: SQLException during enrollment: " + e.getMessage());
            return result;
        }
    }

    private boolean dropCourse(String studentUsername, String courseCode) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID and course ID
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                return false; // Student not found
            }

            String getCourseIdSql = "SELECT id FROM courses WHERE course_code = ?";
            pstmt = conn.prepareStatement(getCourseIdSql);
            pstmt.setString(1, courseCode);
            ResultSet courseRs = pstmt.executeQuery();

            Long courseId = null;
            if (courseRs.next()) {
                courseId = courseRs.getLong("id");
            }
            courseRs.close();
            pstmt.close();

            if (courseId == null) {
                return false; // Course not found
            }

            String sql = "UPDATE course_enrollments SET status = 'dropped' WHERE student_id = ? AND course_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            pstmt.setLong(2, courseId);

            return pstmt.executeUpdate() > 0;
        } finally {
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    private Map<String, Object> getDashboardStats(String studentUsername) throws SQLException {
        Map<String, Object> stats = new HashMap<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                // Return empty stats if student not found
                stats.put("enrolledCoursesCount", 0);
                stats.put("totalCredits", 0);
                stats.put("pendingAssignments", 0);
                stats.put("currentGPA", "0.0");
                return stats;
            }

            // Get enrolled courses count and total credits
            String sql = "SELECT COUNT(*) as course_count, COALESCE(SUM(c.credits), 0) as total_credits " +
                    "FROM courses c " +
                    "JOIN course_enrollments e ON c.id = e.course_id " +
                    "WHERE e.student_id = ? AND e.status = 'active'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                stats.put("enrolledCoursesCount", rs.getInt("course_count"));
                stats.put("totalCredits", rs.getInt("total_credits"));
            } else {
                stats.put("enrolledCoursesCount", 0);
                stats.put("totalCredits", 0);
            }

            // Pending assignments: count future-due or undated assignments in enrolled
            // courses
            closeQuietly(rs, pstmt);
            sql = "SELECT COUNT(*) AS pending_count " +
                    "FROM assignments a " +
                    "JOIN course_enrollments e ON a.course_id = e.course_id " +
                    "WHERE e.student_id = ? AND e.status = 'active' " +
                    "AND (a.due_date IS NULL OR a.due_date >= CURRENT_DATE)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();
            int pendingAssignments = 0;
            if (rs.next()) {
                pendingAssignments = rs.getInt("pending_count");
            }
            stats.put("pendingAssignments", pendingAssignments);

            // GPA: average grade points over credits using grades table with letter grades
            closeQuietly(rs, pstmt);
            sql = "SELECT g.grade, c.credits " +
                    "FROM grades g JOIN courses c ON g.course_id = c.id " +
                    "WHERE g.student_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();
            double totalGradePoints = 0.0;
            int totalGpaCredits = 0;
            while (rs.next()) {
                String letter = rs.getString("grade");
                int credits = rs.getInt("credits");
                double points = convertLetterToPoints(letter);
                if (credits > 0) {
                    totalGradePoints += points * credits;
                    totalGpaCredits += credits;
                }
            }
            String gpa = totalGpaCredits > 0 ? String.format("%.2f", totalGradePoints / totalGpaCredits) : "0.0";
            stats.put("currentGPA", gpa);

        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }

        return stats;
    }

    private void closeQuietly(ResultSet rs, PreparedStatement pstmt) {
        try {
            if (rs != null)
                rs.close();
        } catch (SQLException ignored) {
        }
        try {
            if (pstmt != null)
                pstmt.close();
        } catch (SQLException ignored) {
        }
    }

    private double convertLetterToPoints(String gradeLetter) {
        if (gradeLetter == null)
            return 0.0;
        String g = gradeLetter.trim().toUpperCase();
        switch (g) {
            case "A+":
            case "A":
                return 4.0;
            case "A-":
                return 3.7;
            case "B+":
                return 3.3;
            case "B":
                return 3.0;
            case "B-":
                return 2.7;
            case "C+":
                return 2.3;
            case "C":
                return 2.0;
            case "C-":
                return 1.7;
            case "D+":
                return 1.3;
            case "D":
                return 1.0;
            case "D-":
                return 0.7;
            default:
                // try numeric fallback
                try {
                    int percent = Integer.parseInt(g.replace("%", ""));
                    if (percent >= 90)
                        return 4.0;
                    if (percent >= 85)
                        return 3.7;
                    if (percent >= 80)
                        return 3.3;
                    if (percent >= 75)
                        return 3.0;
                    if (percent >= 70)
                        return 2.7;
                    if (percent >= 65)
                        return 2.3;
                    if (percent >= 60)
                        return 2.0;
                    if (percent >= 55)
                        return 1.7;
                    if (percent >= 50)
                        return 1.0;
                    return 0.0;
                } catch (NumberFormatException ignored) {
                    return 0.0;
                }
        }
    }

    private Course mapResultSetToCourse(ResultSet rs) throws SQLException {
        Course course = new Course();
        course.setId(rs.getLong("id"));
        course.setCourseCode(rs.getString("course_code"));
        course.setCourseName(rs.getString("course_name"));
        course.setCredits(rs.getInt("credits"));

        // Handle potentially missing columns safely
        try {
            course.setDepartment(rs.getString("department"));
        } catch (SQLException e) {
            course.setDepartment(null);
        }

        try {
            course.setDescription(rs.getString("description"));
        } catch (SQLException e) {
            course.setDescription(null);
        }

        try {
            course.setTeacherId(rs.getString("teacher_id"));
        } catch (SQLException e) {
            course.setTeacherId(null);
        }

        try {
            course.setTeacherName(rs.getString("teacher_name"));
        } catch (SQLException e) {
            course.setTeacherName(null);
        }

        return course;
    }

    private List<Map<String, Object>> getStudentAssignments(String studentUsername) throws SQLException {
        List<Map<String, Object>> assignments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                return assignments;
            }

            // Get assignments for enrolled courses
            String sql = "SELECT a.*, c.course_code, c.course_name " +
                    "FROM assignments a " +
                    "JOIN courses c ON a.course_id = c.id " +
                    "JOIN course_enrollments e ON c.id = e.course_id " +
                    "WHERE e.student_id = ? AND e.status = 'active' " +
                    "ORDER BY a.due_date ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> assignment = new HashMap<>();
                assignment.put("id", rs.getLong("id"));
                assignment.put("title", rs.getString("title"));
                assignment.put("description", rs.getString("description"));
                assignment.put("dueDate", rs.getTimestamp("due_date").toString());
                assignment.put("courseCode", rs.getString("course_code"));
                assignment.put("courseName", rs.getString("course_name"));
                assignments.add(assignment);
            }
        } catch (SQLException e) {
            // If assignments table doesn't exist, create it and return empty list
            System.out.println("Note: Assignments table might not exist: " + e.getMessage());
            try (Connection retryConn = DatabaseConnection.getConnection()) {
                createAssignmentsTable(retryConn);
            } catch (SQLException createError) {
                System.err.println("Failed to create assignments table: " + createError.getMessage());
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }

        return assignments;
    }

    private List<Map<String, Object>> getStudentGrades(String studentUsername) throws SQLException {
        List<Map<String, Object>> grades = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                return grades;
            }

            // Get grades for enrolled courses
            String sql = "SELECT g.grade, c.course_code, c.course_name, c.credits, u.full_name as teacher_name " +
                    "FROM grades g " +
                    "JOIN courses c ON g.course_id = c.id " +
                    "JOIN users u ON c.teacher_id = u.id " +
                    "WHERE g.student_id = ? " +
                    "ORDER BY c.course_code";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> grade = new HashMap<>();
                grade.put("courseCode", rs.getString("course_code"));
                grade.put("courseName", rs.getString("course_name"));
                grade.put("credits", rs.getInt("credits"));
                grade.put("grade", rs.getString("grade"));
                grade.put("teacherName", rs.getString("teacher_name"));
                grades.add(grade);
            }
        } catch (SQLException e) {
            // If grades table doesn't exist, create it and return empty list
            System.out.println("Note: Grades table might not exist: " + e.getMessage());
            try (Connection retryConn = DatabaseConnection.getConnection()) {
                createGradesTable(retryConn);
            } catch (SQLException createError) {
                System.err.println("Failed to create grades table: " + createError.getMessage());
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }

        return grades;
    }

    private List<Map<String, Object>> getTeacherOfficeHours(String studentUsername) throws SQLException {
        List<Map<String, Object>> classSchedules = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();

            // Get student ID from username
            String getUserIdSql = "SELECT id FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(getUserIdSql);
            pstmt.setString(1, studentUsername);
            ResultSet userRs = pstmt.executeQuery();

            Long studentId = null;
            if (userRs.next()) {
                studentId = userRs.getLong("id");
            }
            userRs.close();
            pstmt.close();

            if (studentId == null) {
                return classSchedules;
            }

            // Get class schedules for teachers of enrolled courses
            String sql = "SELECT cs.*, u.full_name as teacher_name, c.course_code, c.course_name " +
                    "FROM class_schedules cs " +
                    "JOIN users u ON cs.teacher_id = u.id " +
                    "JOIN courses c ON c.teacher_id = u.id " +
                    "JOIN course_enrollments e ON c.id = e.course_id " +
                    "WHERE e.student_id = ? AND e.status = 'active' " +
                    "ORDER BY cs.day_of_week, cs.start_time";

            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, studentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> schedule = new HashMap<>();
                schedule.put("teacherName", rs.getString("teacher_name"));
                schedule.put("courseCode", rs.getString("course_code"));
                schedule.put("courseName", rs.getString("course_name"));
                schedule.put("day", rs.getString("day_of_week"));
                schedule.put("startTime", rs.getString("start_time"));
                schedule.put("endTime", rs.getString("end_time"));
                schedule.put("location", rs.getString("location"));
                classSchedules.add(schedule);
            }
        } catch (SQLException e) {
            // If class_schedules table doesn't exist, create it and return empty list
            System.out.println("Note: Class schedules table might not exist: " + e.getMessage());
            try (Connection retryConn = DatabaseConnection.getConnection()) {
                createClassScheduleTable(retryConn);
            } catch (SQLException createError) {
                System.err.println("Failed to create class schedules table: " + createError.getMessage());
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }

        return classSchedules;
    }

    // Helper methods for creating tables
    private void createAssignmentsTable(Connection conn) throws SQLException {
        String createTableSQL = "CREATE TABLE IF NOT EXISTS assignments (" +
                "id INT AUTO_INCREMENT PRIMARY KEY, " +
                "course_id INT NOT NULL, " +
                "title VARCHAR(255) NOT NULL, " +
                "description TEXT, " +
                "due_date DATE, " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE" +
                ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
    }

    private void createGradesTable(Connection conn) throws SQLException {
        String createTableSQL = "CREATE TABLE IF NOT EXISTS grades (" +
                "id INT AUTO_INCREMENT PRIMARY KEY, " +
                "course_id INT NOT NULL, " +
                "student_id INT NOT NULL, " +
                "grade VARCHAR(10) NOT NULL, " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                "UNIQUE KEY unique_grade (course_id, student_id), " +
                "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE, " +
                "FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE" +
                ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
    }

    private void createClassScheduleTable(Connection conn) throws SQLException {
        String createTableSQL = "DROP TABLE IF EXISTS class_schedules";
        PreparedStatement dropStmt = conn.prepareStatement(createTableSQL);
        dropStmt.executeUpdate();
        dropStmt.close();

        createTableSQL = "CREATE TABLE class_schedules (" +
                "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
                "teacher_id BIGINT NOT NULL, " +
                "day_of_week VARCHAR(20) NOT NULL, " +
                "start_time TIME NOT NULL, " +
                "end_time TIME NOT NULL, " +
                "location VARCHAR(255), " +
                "created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE" +
                ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
        stmt.close();
    }

    private boolean updateProfilePicture(String username, String profilePictureUrl) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseConnection.getConnection();

            // First, add profile_picture column if it doesn't exist
            try {
                String addColumnSQL = "ALTER TABLE users ADD COLUMN profile_picture LONGTEXT";
                pstmt = conn.prepareStatement(addColumnSQL);
                pstmt.executeUpdate();
                pstmt.close();
                System.out.println("Added profile_picture column to users table");
            } catch (SQLException e) {
                // Column might already exist, continue
                System.out.println("Profile picture column already exists or error adding it: " + e.getMessage());
            }

            // Update the profile picture
            String sql = "UPDATE users SET profile_picture = ? WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, profilePictureUrl);
            pstmt.setString(2, username);

            int rowsAffected = pstmt.executeUpdate();
            System.out.println(
                    "DEBUG: Updated profile picture for user " + username + ", rows affected: " + rowsAffected);
            return rowsAffected > 0;
        } finally {
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    private User getUserProfile(String username) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM users WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                User user = new User();
                user.setId(rs.getLong("id"));
                user.setFullName(rs.getString("full_name"));
                user.setEmail(rs.getString("email"));
                user.setUsername(rs.getString("username"));
                user.setPhone(rs.getString("phone"));
                user.setDepartment(rs.getString("department"));
                user.setRole(rs.getString("role"));
                user.setStatus(rs.getString("status"));
                user.setEmailVerified(rs.getBoolean("email_verified"));
                try {
                    user.setRegistrationDate(rs.getTimestamp("registration_date").toLocalDateTime());
                } catch (Exception e) {
                    // If registration_date is null or invalid, set to current time
                    user.setRegistrationDate(java.time.LocalDateTime.now());
                }

                // Handle profile picture - check if column exists
                try {
                    String profilePic = rs.getString("profile_picture");
                    user.setProfilePicture(profilePic);
                    System.out.println("DEBUG: Retrieved profile picture for user " + username + ": "
                            + (profilePic != null ? "present (" + profilePic.length() + " chars)" : "null"));
                    if (profilePic != null && profilePic.startsWith("data:image/")) {
                        System.out.println("DEBUG: Profile picture starts with data:image/ - valid format");
                    } else if (profilePic != null) {
                        System.out.println(
                                "DEBUG: Profile picture does not start with data:image/ - might be invalid format");
                    }
                } catch (SQLException e) {
                    // Column doesn't exist yet, set to null
                    user.setProfilePicture(null);
                    System.out.println("DEBUG: Profile picture column not found for user " + username);
                }
                return user;
            }
        } finally {
            if (rs != null)
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
        return null;
    }

    private boolean updateUserProfile(String username, String fullName, String email, String phone, String department)
            throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DatabaseConnection.getConnection();
            String sql = "UPDATE users SET full_name = ?, email = ?, phone = ?, department = ? WHERE username = ? AND role = 'STUDENT'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, fullName);
            pstmt.setString(2, email);
            pstmt.setString(3, phone);
            pstmt.setString(4, department);
            pstmt.setString(5, username);

            return pstmt.executeUpdate() > 0;
        } finally {
            if (pstmt != null)
                try {
                    pstmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            if (conn != null)
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
        }
    }

    private Map<String, Object> changeUserPassword(String username, String currentPassword, String newPassword) {
        Map<String, Object> result = new HashMap<>();

        try {
            Connection conn = DatabaseConnection.getConnection();

            // First verify current password
            String verifySql = "SELECT password FROM users WHERE username = ? AND role = 'STUDENT'";
            PreparedStatement verifyStmt = conn.prepareStatement(verifySql);
            verifyStmt.setString(1, username);
            ResultSet rs = verifyStmt.executeQuery();

            if (!rs.next()) {
                result.put("success", false);
                result.put("message", "User not found");
                rs.close();
                verifyStmt.close();
                conn.close();
                return result;
            }

            String storedPassword = rs.getString("password");
            rs.close();
            verifyStmt.close();

            // For now, we'll do a simple string comparison (in production, use proper
            // password hashing)
            if (!currentPassword.equals(storedPassword)) {
                result.put("success", false);
                result.put("message", "Current password is incorrect");
                conn.close();
                return result;
            }

            // Update password
            String updateSql = "UPDATE users SET password = ? WHERE username = ? AND role = 'STUDENT'";
            PreparedStatement updateStmt = conn.prepareStatement(updateSql);
            updateStmt.setString(1, newPassword);
            updateStmt.setString(2, username);

            boolean success = updateStmt.executeUpdate() > 0;
            result.put("success", success);
            result.put("message", success ? "Password changed successfully" : "Failed to change password");

            updateStmt.close();
            conn.close();

        } catch (SQLException e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Database error occurred");
        }

        return result;
    }
}
