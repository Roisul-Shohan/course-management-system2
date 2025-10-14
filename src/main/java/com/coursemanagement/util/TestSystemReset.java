package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class TestSystemReset {
    public static void main(String[] args) {
        System.out.println("=== TESTING SYSTEM RESET DATABASE CONNECTION ===");
        
        Connection conn = null;
        try {
            // Get database connection
            String url = "jdbc:mysql://localhost:3306/course_management?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            String username = "root";
            String password = "ilovemysql";
            
            System.out.println("Loading MySQL driver...");
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("✅ MySQL driver loaded successfully");
            
            System.out.println("Connecting to database: " + url);
            conn = DriverManager.getConnection(url, username, password);
            System.out.println("✅ Database connection established");
            
            // Test basic operations
            System.out.println("\n--- Testing database operations ---");
            
            // Count users
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM users")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    System.out.println("👥 Current users count: " + rs.getInt("count"));
                }
            }
            
            // Check user date fields
            System.out.println("\n--- Checking user date fields ---");
            try (PreparedStatement stmt = conn.prepareStatement("SELECT id, username, full_name, registration_date, approved_date FROM users")) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    System.out.println("User ID: " + rs.getLong("id"));
                    System.out.println("  Username: " + rs.getString("username"));
                    System.out.println("  Full Name: " + rs.getString("full_name"));
                    System.out.println("  Registration Date: " + rs.getTimestamp("registration_date"));
                    System.out.println("  Approved Date: " + rs.getTimestamp("approved_date"));
                    System.out.println("---");
                }
            }
            
            // Count courses
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM courses")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    System.out.println("📚 Current courses count: " + rs.getInt("count"));
                }
            }
            
            // Show course details
            System.out.println("\n--- Course Details ---");
            try (PreparedStatement stmt = conn.prepareStatement("SELECT * FROM courses")) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    System.out.println("Course ID: " + rs.getLong("id"));
                    System.out.println("  Course Code: " + rs.getString("course_code"));
                    System.out.println("  Course Name: " + rs.getString("course_name"));
                    System.out.println("  Credits: " + rs.getInt("credits"));
                    System.out.println("  Description: " + rs.getString("description"));
                    System.out.println("  Teacher ID: " + rs.getString("teacher_id"));
                    System.out.println("  Teacher Name: " + rs.getString("teacher_name"));
                    System.out.println("---");
                }
            }
            
            // Count enrollments
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM enrollments")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    System.out.println("📝 Current enrollments count: " + rs.getInt("count"));
                }
            } catch (SQLException e) {
                System.out.println("ℹ️  Enrollments table might not exist: " + e.getMessage());
            }
            
            // Count announcements
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM announcements")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    System.out.println("📢 Current announcements count: " + rs.getInt("count"));
                }
            } catch (SQLException e) {
                System.out.println("ℹ️  Announcements table might not exist: " + e.getMessage());
            }
            
            // Check if enrollments table exists
            System.out.println("\n--- Checking enrollments table ---");
            try (PreparedStatement stmt = conn.prepareStatement("SHOW TABLES LIKE 'enrollments'")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    System.out.println("✅ enrollments table EXISTS");
                    
                    // Show structure
                    try (PreparedStatement descStmt = conn.prepareStatement("DESCRIBE enrollments")) {
                        ResultSet descRs = descStmt.executeQuery();
                        while (descRs.next()) {
                            System.out.println("  " + descRs.getString("Field") + ": " + descRs.getString("Type"));
                        }
                    }
                } else {
                    System.out.println("❌ enrollments table does NOT exist");
                }
            }
            
            System.out.println("\n✅ All database tests completed successfully");
            
        } catch (Exception e) {
            System.err.println("❌ Error during database test: " + e.getMessage());
            e.printStackTrace();
            
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                    System.out.println("🔌 Database connection closed");
                } catch (SQLException e) {
                    System.err.println("Error closing connection: " + e.getMessage());
                }
            }
        }
    }
}
