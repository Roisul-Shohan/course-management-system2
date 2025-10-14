package com.coursemanagement.servlet;

import com.coursemanagement.util.DatabaseConnection;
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
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.Map;
import java.util.List;
import java.util.ArrayList;

@WebServlet("/api/teacher/*")
public class TeacherServlet extends HttpServlet {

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
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        System.out.println("DEBUG: TeacherServlet - User from session: " + (user != null ? user.getUsername() + " (" + user.getRole() + ")" : "null"));
        if (!"teacher".equalsIgnoreCase(user.getRole()) && !"admin".equalsIgnoreCase(user.getRole())) {
            System.out.println("DEBUG: TeacherServlet - Access denied for user role: " + user.getRole());
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
            return;
        }
        
        String pathInfo = request.getPathInfo();
        System.out.println("DEBUG: TeacherServlet - Request path: " + pathInfo);
        
        if (pathInfo == null) {
            sendErrorResponse(response, "Invalid endpoint");
            return;
        }
        
        try {
            switch (pathInfo) {
                case "/dashboard-stats":
                    getTeacherDashboardStats(request, response, user);
                    break;
                case "/my-courses":
                    getTeacherCourses(request, response, user);
                    break;
                case "/course-students":
                    getCourseStudents(request, response);
                    break;
                case "/assignments":
                    getTeacherAssignments(request, response, user);
                    break;
                case "/grades":
                    getTeacherGrades(request, response, user);
                    break;
                case "/class-schedules":
                    getTeacherClassSchedules(request, response, user);
                    break;
                default:
                    sendErrorResponse(response, "Unknown endpoint: " + pathInfo);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"Internal server error\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Unauthorized\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        System.out.println("DEBUG: TeacherServlet POST - User from session: " + (user != null ? user.getUsername() + " (" + user.getRole() + ")" : "null"));
        if (!"teacher".equalsIgnoreCase(user.getRole()) && !"admin".equalsIgnoreCase(user.getRole())) {
            System.out.println("DEBUG: TeacherServlet POST - Access denied for user role: " + user.getRole());
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
            return;
        }
        
        String pathInfo = request.getPathInfo();
        System.out.println("DEBUG: TeacherServlet POST - Request path: " + pathInfo);
        
        if (pathInfo == null) {
            sendErrorResponse(response, "Invalid endpoint");
            return;
        }
        
        try {
            switch (pathInfo) {
                case "/create-assignment":
                    createAssignment(request, response);
                    break;
                case "/submit-grade":
                    submitGrade(request, response);
                    break;
                case "/schedule-office-hours":
                case "/schedule-class-schedule":
                    scheduleClassSchedule(request, response);
                    break;
                case "/delete-assignment":
                    deleteAssignment(request, response);
                    break;
                case "/delete-grade":
                    deleteGrade(request, response);
                    break;
                case "/delete-schedule":
                    deleteClassSchedule(request, response);
                    break;
                default:
                    sendErrorResponse(response, "Unknown endpoint: " + pathInfo);
            }
        } catch (Exception e) {
            e.printStackTrace();
            sendErrorResponse(response, "Internal server error: " + e.getMessage());
        }
    }

    private void getTeacherDashboardStats(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        
        String teacherUsername = user.getUsername();
        String teacherFullName = user.getFullName();
        System.out.println("DEBUG: getTeacherDashboardStats - Teacher username: " + teacherUsername);
        System.out.println("DEBUG: getTeacherDashboardStats - Teacher full name: " + teacherFullName);

        try (Connection conn = DatabaseConnection.getConnection()) {
            // Get teacher's courses count - check both teacher_id (numeric) and teacher_name (username)
            String coursesQuery = "SELECT COUNT(*) as course_count FROM courses WHERE teacher_id = ? OR teacher_name = ?";
            PreparedStatement coursesStmt = conn.prepareStatement(coursesQuery);
            coursesStmt.setLong(1, user.getId());
            coursesStmt.setString(2, teacherUsername);
            ResultSet coursesRs = coursesStmt.executeQuery();
            
            int courseCount = 0;
            if (coursesRs.next()) {
                courseCount = coursesRs.getInt("course_count");
            }
            System.out.println("DEBUG: Found " + courseCount + " courses for teacher: " + teacherUsername);

            // Get total students enrolled in teacher's courses
            String studentsQuery = "SELECT COUNT(DISTINCT e.student_id) as student_count " +
                                 "FROM course_enrollments e " +
                                 "JOIN courses c ON e.course_id = c.id " +
                                 "WHERE (c.teacher_id = ? OR c.teacher_name = ?) AND e.status = 'active'";
            PreparedStatement studentsStmt = conn.prepareStatement(studentsQuery);
            studentsStmt.setLong(1, user.getId());
            studentsStmt.setString(2, teacherUsername);
            ResultSet studentsRs = studentsStmt.executeQuery();
            
            int studentCount = 0;
            if (studentsRs.next()) {
                studentCount = studentsRs.getInt("student_count");
            }

            // Get total credits for teacher's courses
            String creditsQuery = "SELECT SUM(credits) as total_credits FROM courses WHERE teacher_id = ? OR teacher_name = ?";
            PreparedStatement creditsStmt = conn.prepareStatement(creditsQuery);
            creditsStmt.setLong(1, user.getId());
            creditsStmt.setString(2, teacherUsername);
            ResultSet creditsRs = creditsStmt.executeQuery();
            
            int totalCredits = 0;
            if (creditsRs.next()) {
                totalCredits = creditsRs.getInt("total_credits");
            }

            Map<String, Object> stats = new HashMap<>();
            stats.put("courseCount", courseCount);
            stats.put("studentCount", studentCount);
            stats.put("totalCredits", totalCredits);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("stats", stats);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void getTeacherCourses(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        
        String teacherUsername = user.getUsername();
        String teacherFullName = user.getFullName();
        System.out.println("DEBUG: getTeacherCourses - Teacher username: " + teacherUsername);
        System.out.println("DEBUG: getTeacherCourses - Teacher full name: " + teacherFullName);

        try (Connection conn = DatabaseConnection.getConnection()) {
            // First, let's see what columns actually exist
            String debugQuery = "SELECT * FROM courses LIMIT 1";
            PreparedStatement debugStmt = conn.prepareStatement(debugQuery);
            ResultSet debugRs = debugStmt.executeQuery();
            
            if (debugRs.getMetaData() != null) {
                System.out.println("DEBUG: Courses table columns:");
                for (int i = 1; i <= debugRs.getMetaData().getColumnCount(); i++) {
                    System.out.println("- " + debugRs.getMetaData().getColumnName(i) + 
                                     " (" + debugRs.getMetaData().getColumnTypeName(i) + ")");
                }
            }
            
            String query = "SELECT c.id, c.course_code, c.course_name, c.description, c.credits, c.teacher_id, c.teacher_name, " +
                          "(SELECT COUNT(*) FROM course_enrollments e WHERE e.course_id = c.id AND e.status = 'active') as student_count " +
                          "FROM courses c WHERE c.teacher_id = ? OR c.teacher_name = ?";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setLong(1, user.getId());
            stmt.setString(2, user.getUsername());
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> courses = new ArrayList<>();
            
            while (rs.next()) {
                Map<String, Object> course = new HashMap<>();
                Long courseId = rs.getLong("id");
                course.put("id", courseId);
                course.put("courseCode", rs.getString("course_code"));
                course.put("courseName", rs.getString("course_name"));
                course.put("description", rs.getString("description"));
                course.put("credits", rs.getInt("credits"));
                course.put("studentCount", rs.getInt("student_count"));
                
                // Handle created_at column that might not exist
                try {
                    course.put("createdAt", rs.getTimestamp("created_at") != null ? rs.getTimestamp("created_at").toString() : "");
                } catch (SQLException e) {
                    // Column doesn't exist, use current date
                    course.put("createdAt", java.time.LocalDateTime.now().toString());
                    System.out.println("DEBUG: created_at column not found, using current timestamp");
                }
                
                courses.add(course);
                System.out.println("DEBUG TeacherServlet: Added course ID=" + courseId + ", Code=" + course.get("courseCode") + ", Name=" + course.get("courseName"));
            }

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("courses", courses);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void getCourseStudents(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String courseId = request.getParameter("courseId");
        if (courseId == null) {
            sendErrorResponse(response, "Course ID is required");
            return;
        }

        try (Connection conn = DatabaseConnection.getConnection()) {
            // Debug: Check course_enrollments table structure
            String debugQuery = "SELECT * FROM course_enrollments LIMIT 1";
            try {
                PreparedStatement debugStmt = conn.prepareStatement(debugQuery);
                ResultSet debugRs = debugStmt.executeQuery();
                
                if (debugRs.getMetaData() != null) {
                    System.out.println("DEBUG: Course_enrollments table columns:");
                    for (int i = 1; i <= debugRs.getMetaData().getColumnCount(); i++) {
                        System.out.println("- " + debugRs.getMetaData().getColumnName(i) + 
                                         " (" + debugRs.getMetaData().getColumnTypeName(i) + ")");
                    }
                }
            } catch (SQLException e) {
                System.out.println("DEBUG: Could not check course_enrollments table structure: " + e.getMessage());
            }
            
            // Get course information for the given course ID
            String getCourseQuery = "SELECT course_code, course_name FROM courses WHERE id = ?";
            PreparedStatement courseStmt = conn.prepareStatement(getCourseQuery);
            courseStmt.setInt(1, Integer.parseInt(courseId));
            ResultSet courseRs = courseStmt.executeQuery();
            
            String courseCode = null;
            String courseName = null;
            if (courseRs.next()) {
                courseCode = courseRs.getString("course_code");
                courseName = courseRs.getString("course_name");
            }
            
            System.out.println("DEBUG: getCourseStudents - Course ID: " + courseId + ", Course Code: " + courseCode);
            
            if (courseCode == null) {
                System.out.println("DEBUG: Course not found for ID: " + courseId);
                // Return empty result
                List<Map<String, Object>> students = new ArrayList<>();
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("students", students);
                sendJsonResponse(response, result);
                return;
            }
            
            // Debug: Check what enrollments exist for this course using the correct table
            String debugEnrollQuery = "SELECT student_id, status FROM course_enrollments WHERE course_id = ?";
            PreparedStatement debugStmt = conn.prepareStatement(debugEnrollQuery);
            debugStmt.setInt(1, Integer.parseInt(courseId));
            ResultSet debugRs = debugStmt.executeQuery();
            
            System.out.println("DEBUG: Course_enrollments for course ID " + courseId + " (" + courseCode + "):");
            while (debugRs.next()) {
                System.out.println("  - Student ID: " + debugRs.getString("student_id") + 
                                 ", Status: " + debugRs.getString("status"));
            }
            
            // Now get students enrolled in this course using the correct course_enrollments table
            String query = "SELECT u.id, u.username, u.full_name, ce.enrollment_date " +
                          "FROM users u " +
                          "JOIN course_enrollments ce ON u.id = ce.student_id " +
                          "WHERE ce.course_id = ? AND u.role = 'STUDENT' AND ce.status = 'active'";
            
            System.out.println("DEBUG: Executing query: " + query.replace("?", courseId));
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setInt(1, Integer.parseInt(courseId));
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> students = new ArrayList<>();
            
            System.out.println("DEBUG: Searching for students in course: " + courseCode);
            int studentCount = 0;
            while (rs.next()) {
                studentCount++;
                Map<String, Object> student = new HashMap<>();
                student.put("id", rs.getInt("id"));
                student.put("username", rs.getString("username"));
                student.put("fullName", rs.getString("full_name"));
                
                System.out.println("DEBUG: Found student " + studentCount + ": " + 
                                 rs.getString("full_name") + " (" + rs.getString("username") + "), ID: " + rs.getInt("id"));
                
                // Handle enrollment date with fallback
                try {
                    student.put("enrollmentDate", rs.getTimestamp("enrollment_date").toString());
                } catch (SQLException e) {
                    student.put("enrollmentDate", "N/A");
                    System.out.println("DEBUG: enrollment_date column not found, using N/A");
                }
                
                students.add(student);
            }
            
            System.out.println("DEBUG: Total students found for " + courseCode + ": " + studentCount);

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("students", students);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void getTeacherAssignments(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        
        String teacherUsername = user.getUsername();

        try (Connection conn = DatabaseConnection.getConnection()) {
            // Create assignments table if it doesn't exist
            createAssignmentsTable(conn);
            
            String query = "SELECT a.*, c.course_code as course_code, c.course_name as course_name " +
                          "FROM assignments a " +
                          "JOIN courses c ON a.course_id = c.id " +
                          "WHERE c.teacher_id = ? OR c.teacher_name = ? " +
                          "ORDER BY a.due_date DESC";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setLong(1, user.getId());
            stmt.setString(2, user.getUsername());
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> assignments = new ArrayList<>();
            
            while (rs.next()) {
                Map<String, Object> assignment = new HashMap<>();
                assignment.put("id", rs.getInt("id"));
                assignment.put("title", rs.getString("title"));
                assignment.put("description", rs.getString("description"));
                assignment.put("courseCode", rs.getString("course_code"));
                assignment.put("courseName", rs.getString("course_name"));
                assignment.put("dueDate", rs.getDate("due_date").toString());
                assignment.put("createdAt", rs.getTimestamp("created_date").toString());
                assignment.put("canDelete", true); // Teacher can delete their own assignments
                assignments.add(assignment);
            }

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("assignments", assignments);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void createAssignment(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String courseId = request.getParameter("courseId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String dueDate = request.getParameter("dueDate");
        
        if (courseId == null || title == null || description == null || dueDate == null) {
            sendErrorResponse(response, "Missing required parameters");
            return;
        }

        // Get the current user (teacher) from the session
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");
        if (user == null) {
            sendErrorResponse(response, "User not authenticated");
            return;
        }
        String teacherId = String.valueOf(user.getId());

        try (Connection conn = DatabaseConnection.getConnection()) {
            createAssignmentsTable(conn);
            
            String query = "INSERT INTO assignments (course_id, teacher_id, title, description, due_date, max_points, submission_type, created_date) " +
                          "VALUES (?, ?, ?, ?, ?, 100, 'online', NOW())";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setString(1, courseId);
            stmt.setString(2, teacherId);
            stmt.setString(3, title);
            stmt.setString(4, description);
            // Handle date format properly - the input is just a date without time
            stmt.setDate(5, java.sql.Date.valueOf(dueDate));
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                Map<String, Object> successResult = new HashMap<>();
                successResult.put("success", true);
                successResult.put("message", "Assignment created successfully");
                sendJsonResponse(response, successResult);
            } else {
                sendErrorResponse(response, "Failed to create assignment");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void submitGrade(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String courseId = request.getParameter("courseId");
        String studentId = request.getParameter("studentId");
        String grade = request.getParameter("grade");
        
        System.out.println("DEBUG: submitGrade - courseId: " + courseId);
        System.out.println("DEBUG: submitGrade - studentId: " + studentId);
        System.out.println("DEBUG: submitGrade - grade: " + grade);
        
        if (courseId == null || studentId == null || grade == null) {
            System.out.println("DEBUG: submitGrade - Missing parameters: courseId=" + courseId + ", studentId=" + studentId + ", grade=" + grade);
            sendErrorResponse(response, "Missing required parameters");
            return;
        }

        try (Connection conn = DatabaseConnection.getConnection()) {
            createGradesTable(conn);
            
            // Check if grade already exists
            String checkQuery = "SELECT id FROM grades WHERE course_id = ? AND student_id = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkQuery);
            checkStmt.setLong(1, Long.parseLong(courseId));
            checkStmt.setLong(2, Long.parseLong(studentId));
            ResultSet rs = checkStmt.executeQuery();
            
            String query;
            PreparedStatement stmt;
            
            if (rs.next()) {
                // Update existing grade
                query = "UPDATE grades SET grade = ?, updated_date = NOW() WHERE course_id = ? AND student_id = ?";
                stmt = conn.prepareStatement(query);
                stmt.setString(1, grade);
                stmt.setLong(2, Long.parseLong(courseId));
                stmt.setLong(3, Long.parseLong(studentId));
            } else {
                // Insert new grade
                query = "INSERT INTO grades (course_id, student_id, grade, created_date) VALUES (?, ?, ?, NOW())";
                stmt = conn.prepareStatement(query);
                stmt.setLong(1, Long.parseLong(courseId));
                stmt.setLong(2, Long.parseLong(studentId));
                stmt.setString(3, grade);
            }
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                Map<String, Object> successResult = new HashMap<>();
                successResult.put("success", true);
                successResult.put("message", "Grade submitted successfully");
                sendJsonResponse(response, successResult);
            } else {
                sendErrorResponse(response, "Failed to submit grade");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void scheduleClassSchedule(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String teacherId = request.getParameter("teacherId");
        String courseId = request.getParameter("courseId");
        String day = request.getParameter("day");
        String startTime = request.getParameter("startTime");
        String endTime = request.getParameter("endTime");
        String location = request.getParameter("location");
        
        System.out.println("DEBUG: scheduleClassSchedule - teacherId: " + teacherId);
        System.out.println("DEBUG: scheduleClassSchedule - courseId: " + courseId);
        System.out.println("DEBUG: scheduleClassSchedule - day: " + day);
        System.out.println("DEBUG: scheduleClassSchedule - startTime: " + startTime);
        System.out.println("DEBUG: scheduleClassSchedule - endTime: " + endTime);
        System.out.println("DEBUG: scheduleClassSchedule - location: " + location);
        
        if (teacherId == null || courseId == null || day == null || startTime == null || endTime == null || location == null) {
            System.out.println("DEBUG: scheduleClassSchedule - Missing parameters");
            sendErrorResponse(response, "Missing required parameters");
            return;
        }

        try (Connection conn = DatabaseConnection.getConnection()) {
            createClassScheduleTable(conn);
            
            String query = "INSERT INTO class_schedules (teacher_id, course_id, day_of_week, start_time, end_time, location, created_date) " +
                          "VALUES (?, ?, ?, ?, ?, ?, NOW())";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setLong(1, Long.parseLong(teacherId));
            stmt.setLong(2, Long.parseLong(courseId));
            stmt.setString(3, day);
            stmt.setString(4, startTime);
            stmt.setString(5, endTime);
            stmt.setString(6, location);
            
            int result = stmt.executeUpdate();
            
            Map<String, Object> successResult = new HashMap<>();
            successResult.put("success", true);
            successResult.put("message", "Class schedule updated successfully");
            sendJsonResponse(response, successResult);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    // Helper methods for creating tables
    private void createAssignmentsTable(Connection conn) throws SQLException {
        // First, drop the existing assignments table to fix schema issues
        try {
            PreparedStatement dropStmt = conn.prepareStatement("DROP TABLE IF EXISTS assignments");
            dropStmt.executeUpdate();
            System.out.println("DEBUG: Dropped existing assignments table");
        } catch (SQLException e) {
            System.out.println("DEBUG: Could not drop assignments table: " + e.getMessage());
        }
        
        String createTableSQL = "CREATE TABLE assignments (" +
                               "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
                               "course_id VARCHAR(20) NOT NULL, " +
                               "teacher_id VARCHAR(20) NOT NULL, " +
                               "title VARCHAR(500) NOT NULL, " +
                               "description TEXT NOT NULL, " +
                               "due_date DATE NOT NULL, " +
                               "max_points INT DEFAULT 100, " +
                               "submission_type VARCHAR(50) DEFAULT 'online', " +
                               "created_date DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                               "INDEX idx_assignments_course (course_id), " +
                               "INDEX idx_assignments_teacher (teacher_id)" +
                               ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
        System.out.println("DEBUG: Created new assignments table with correct schema");
    }

    private void createGradesTable(Connection conn) throws SQLException {
        // First, drop the existing grades table to fix schema issues
        try {
            PreparedStatement dropStmt = conn.prepareStatement("DROP TABLE IF EXISTS grades");
            dropStmt.executeUpdate();
            System.out.println("DEBUG: Dropped existing grades table");
        } catch (SQLException e) {
            System.out.println("DEBUG: Could not drop grades table: " + e.getMessage());
        }
        
        String createTableSQL = "CREATE TABLE grades (" +
                               "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
                               "course_id BIGINT NOT NULL, " +
                               "student_id BIGINT NOT NULL, " +
                               "grade VARCHAR(10) NOT NULL, " +
                               "created_date DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                               "updated_date DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, " +
                               "UNIQUE KEY unique_grade (course_id, student_id), " +
                               "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE, " +
                               "FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE" +
                               ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
        System.out.println("DEBUG: Created new grades table with correct schema");
    }

    private void createClassScheduleTable(Connection conn) throws SQLException {
        // First, drop the existing schedule tables to fix schema issues
        try {
            PreparedStatement dropStmt1 = conn.prepareStatement("DROP TABLE IF EXISTS office_hours");
            dropStmt1.executeUpdate();
            PreparedStatement dropStmt2 = conn.prepareStatement("DROP TABLE IF EXISTS class_schedules");
            dropStmt2.executeUpdate();
            System.out.println("DEBUG: Dropped existing schedule tables");
        } catch (SQLException e) {
            System.out.println("DEBUG: Could not drop schedule tables: " + e.getMessage());
        }
        
        String createTableSQL = "CREATE TABLE class_schedules (" +
                               "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
                               "teacher_id BIGINT NOT NULL, " +
                               "course_id BIGINT, " +
                               "day_of_week VARCHAR(20) NOT NULL, " +
                               "start_time TIME NOT NULL, " +
                               "end_time TIME NOT NULL, " +
                               "location VARCHAR(255), " +
                               "created_date DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                               "FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE, " +
                               "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE" +
                               ")";
        PreparedStatement stmt = conn.prepareStatement(createTableSQL);
        stmt.executeUpdate();
        System.out.println("DEBUG: Created new class_schedules table with correct schema");
    }

    private void getTeacherGrades(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        
        String teacherUsername = user.getUsername();

        try (Connection conn = DatabaseConnection.getConnection()) {
            createGradesTable(conn);
            
            String query = "SELECT g.*, c.course_code as course_code, c.course_name as course_name, " +
                          "u.username, u.full_name as student_name " +
                          "FROM grades g " +
                          "JOIN courses c ON g.course_id = c.id " +
                          "JOIN users u ON g.student_id = u.id " +
                          "WHERE c.teacher_id = ? OR c.teacher_name = ? " +
                          "ORDER BY c.course_code, u.full_name";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setLong(1, user.getId());
            stmt.setString(2, user.getUsername());
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> grades = new ArrayList<>();
            
            while (rs.next()) {
                Map<String, Object> grade = new HashMap<>();
                grade.put("id", rs.getInt("id"));
                grade.put("courseCode", rs.getString("course_code"));
                grade.put("courseName", rs.getString("course_name"));
                grade.put("studentName", rs.getString("student_name"));
                grade.put("username", rs.getString("username"));
                grade.put("grade", rs.getString("grade"));
                grade.put("updatedAt", rs.getTimestamp("updated_date").toString());
                grade.put("canDelete", true); // Teacher can delete their own grades
                grades.add(grade);
            }

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("grades", grades);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }

    private void sendJsonResponse(HttpServletResponse response, Map<String, Object> data) throws IOException {
        PrintWriter out = response.getWriter();
        out.print(objectMapper.writeValueAsString(data));
        out.flush();
    }

    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        Map<String, Object> error = new HashMap<>();
        error.put("success", false);
        error.put("message", message);
        
        PrintWriter out = response.getWriter();
        out.print(objectMapper.writeValueAsString(error));
        out.flush();
    }
    
    private void deleteAssignment(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String assignmentId = request.getParameter("assignmentId");
        
        if (assignmentId == null) {
            sendErrorResponse(response, "Assignment ID is required");
            return;
        }
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "DELETE FROM assignments WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setInt(1, Integer.parseInt(assignmentId));
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                Map<String, Object> successResult = new HashMap<>();
                successResult.put("success", true);
                successResult.put("message", "Assignment deleted successfully");
                sendJsonResponse(response, successResult);
            } else {
                sendErrorResponse(response, "Assignment not found or failed to delete");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }
    
    private void getTeacherClassSchedules(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            createClassScheduleTable(conn);
            
            String query = "SELECT * FROM class_schedules WHERE teacher_id = ? ORDER BY day_of_week, start_time";
            
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setLong(1, user.getId());
            ResultSet rs = stmt.executeQuery();
            
            List<Map<String, Object>> schedules = new ArrayList<>();
            
            while (rs.next()) {
                Map<String, Object> schedule = new HashMap<>();
                schedule.put("id", rs.getInt("id"));
                schedule.put("day", rs.getString("day_of_week"));
                schedule.put("startTime", rs.getString("start_time"));
                schedule.put("endTime", rs.getString("end_time"));
                schedule.put("location", rs.getString("location"));
                schedule.put("createdAt", rs.getTimestamp("created_date").toString());
                schedule.put("canDelete", true); // Teacher can delete their own schedules
                schedules.add(schedule);
            }

            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("schedules", schedules);
            
            sendJsonResponse(response, result);
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }
    
    private void deleteGrade(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String gradeId = request.getParameter("gradeId");
        
        if (gradeId == null) {
            sendErrorResponse(response, "Grade ID is required");
            return;
        }
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "DELETE FROM grades WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setInt(1, Integer.parseInt(gradeId));
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                Map<String, Object> successResult = new HashMap<>();
                successResult.put("success", true);
                successResult.put("message", "Grade deleted successfully");
                sendJsonResponse(response, successResult);
            } else {
                sendErrorResponse(response, "Grade not found or failed to delete");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }
    
    private void deleteClassSchedule(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String scheduleId = request.getParameter("scheduleId");
        
        if (scheduleId == null) {
            sendErrorResponse(response, "Schedule ID is required");
            return;
        }
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "DELETE FROM class_schedules WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(query);
            stmt.setInt(1, Integer.parseInt(scheduleId));
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                Map<String, Object> successResult = new HashMap<>();
                successResult.put("success", true);
                successResult.put("message", "Class schedule deleted successfully");
                sendJsonResponse(response, successResult);
            } else {
                sendErrorResponse(response, "Class schedule not found or failed to delete");
            }
            
            
        } catch (SQLException e) {
            e.printStackTrace();
            sendErrorResponse(response, "Database error: " + e.getMessage());
        }
    }
}
