package com.coursemanagement.servlet;

import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.dao.UserDAOMySQL;
import com.fasterxml.jackson.databind.ObjectMapper;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/admin/system-reset")
public class SystemResetServlet extends HttpServlet {
    private CourseDAO courseDAO;
    private UserDAOMySQL userDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        courseDAO = new CourseDAO();
        userDAO = new UserDAOMySQL();
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> responseMap = new HashMap<>();
        
        try {
            // Debug logging
            System.out.println("=== SYSTEM RESET REQUEST RECEIVED ===");
            System.out.println("Request Method: " + request.getMethod());
            System.out.println("Content-Type: " + request.getContentType());
            System.out.println("Content-Length: " + request.getContentLength());
            
            // Log all parameters
            System.out.println("Parameters:");
            request.getParameterMap().forEach((key, values) -> {
                System.out.println("  " + key + " = " + java.util.Arrays.toString(values));
            });
            
            // Get admin confirmation parameter
            String confirmReset = request.getParameter("confirmReset");
            System.out.println("confirmReset parameter: '" + confirmReset + "'");
            
            if (!"true".equals(confirmReset)) {
                System.out.println("Reset confirmation failed - confirmReset is not 'true'");
                responseMap.put("success", false);
                responseMap.put("message", "Reset confirmation required");
                responseMap.put("debug_confirmReset", confirmReset);
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }
            
            System.out.println("Reset confirmation successful - proceeding with database reset");
            
            // Perform database reset
            boolean resetSuccess = resetDatabase();
            
            if (resetSuccess) {
                responseMap.put("success", true);
                responseMap.put("message", "Complete system reset successful. All data cleared except admin account.");
            } else {
                responseMap.put("success", false);
                responseMap.put("message", "System reset failed. Please check server logs.");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            responseMap.put("success", false);
            responseMap.put("message", "System reset error: " + e.getMessage());
            responseMap.put("error_type", e.getClass().getSimpleName());
        }
        
        response.getWriter().write(objectMapper.writeValueAsString(responseMap));
    }
    
    private boolean resetDatabase() {
        Connection conn = null;
        try {
            // Get database connection
            String url = "jdbc:mysql://localhost:3306/course_management?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            String username = "root";
            String password = "ilovemysql";
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, username, password);
            conn.setAutoCommit(false); // Use transaction
            
            // Delete all courses
            try (PreparedStatement stmt = conn.prepareStatement("DELETE FROM courses")) {
                int coursesDeleted = stmt.executeUpdate();
                System.out.println("Deleted " + coursesDeleted + " courses");
            }
            
            // Delete enrollments first (foreign key constraints)
            try (PreparedStatement stmt = conn.prepareStatement("DELETE FROM enrollments")) {
                int enrollmentsDeleted = stmt.executeUpdate();
                System.out.println("Deleted " + enrollmentsDeleted + " enrollments");
            } catch (SQLException e) {
                System.out.println("Enrollments table not found or empty: " + e.getMessage());
            }
            
            // Delete all non-admin users (keep only admin accounts)
            try (PreparedStatement stmt = conn.prepareStatement("DELETE FROM users WHERE role != 'ADMIN' AND role != 'admin'")) {
                int usersDeleted = stmt.executeUpdate();
                System.out.println("Deleted " + usersDeleted + " non-admin users");
            }
            
            // Reset admin users to approved status (in case any admin was pending)
            try (PreparedStatement stmt = conn.prepareStatement(
                "UPDATE users SET status = 'approved' WHERE role = 'ADMIN' OR role = 'admin'")) {
                int adminsUpdated = stmt.executeUpdate();
                System.out.println("Updated " + adminsUpdated + " admin accounts to approved status");
            }
            
            // Complete reset - no sample courses are re-inserted
            System.out.println("Complete reset - no sample data re-inserted");
            
            // If there are other tables that need to be reset, add them here
            // For example, if you have enrollment tables, announcements, grades, etc.
            
            // Delete all announcements
            try (PreparedStatement stmt = conn.prepareStatement("DELETE FROM announcements")) {
                int announcementsDeleted = stmt.executeUpdate();
                System.out.println("Deleted " + announcementsDeleted + " announcements");
            } catch (SQLException e) {
                // Announcements table might not exist, that's okay
                System.out.println("Announcements table not found or empty: " + e.getMessage());
            }
            
            // Reset AUTO_INCREMENT values to start fresh
            try (PreparedStatement stmt = conn.prepareStatement("ALTER TABLE courses AUTO_INCREMENT = 1")) {
                stmt.executeUpdate();
                System.out.println("Reset courses AUTO_INCREMENT to 1");
            } catch (SQLException e) {
                System.out.println("Could not reset courses AUTO_INCREMENT: " + e.getMessage());
            }
            
            // Reset other AUTO_INCREMENT values
            try (PreparedStatement stmt = conn.prepareStatement("ALTER TABLE enrollments AUTO_INCREMENT = 1")) {
                stmt.executeUpdate();
                System.out.println("Reset enrollments AUTO_INCREMENT to 1");
            } catch (SQLException e) {
                System.out.println("Could not reset enrollments AUTO_INCREMENT: " + e.getMessage());
            }
            
            try (PreparedStatement stmt = conn.prepareStatement("ALTER TABLE announcements AUTO_INCREMENT = 1")) {
                stmt.executeUpdate();
                System.out.println("Reset announcements AUTO_INCREMENT to 1");
            } catch (SQLException e) {
                System.out.println("Could not reset announcements AUTO_INCREMENT: " + e.getMessage());
            }
            
            // Note: We don't reset users AUTO_INCREMENT to preserve admin user IDs
            
            conn.commit(); // Commit the transaction
            System.out.println("Database reset completed successfully!");
            return true;
            
        } catch (Exception e) {
            System.err.println("Error during database reset: " + e.getMessage());
            e.printStackTrace();
            
            // Rollback on error
            if (conn != null) {
                try {
                    conn.rollback();
                    System.out.println("Transaction rolled back due to error");
                } catch (SQLException rollbackEx) {
                    System.err.println("Error during rollback: " + rollbackEx.getMessage());
                }
            }
            return false;
            
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true); // Restore default
                    conn.close();
                } catch (SQLException e) {
                    System.err.println("Error closing connection: " + e.getMessage());
                }
            }
        }
    }
}
