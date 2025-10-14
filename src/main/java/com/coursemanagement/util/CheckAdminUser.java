package com.coursemanagement.util;

import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.User;
import org.mindrot.jbcrypt.BCrypt;

public class CheckAdminUser {
    
    public static void main(String[] args) {
        System.out.println("=== ADMIN USER DEBUG ===");
        
        UserDAO userDAO = new UserDAO();
        
        // Test finding admin user
        User admin = userDAO.findByUsername("admin");
        
        if (admin != null) {
            System.out.println("✅ Admin user found:");
            System.out.println("  ID: " + admin.getId());
            System.out.println("  Username: " + admin.getUsername());
            System.out.println("  Full Name: " + admin.getFullName());
            System.out.println("  Email: " + admin.getEmail());
            System.out.println("  Role: " + admin.getRole());
            System.out.println("  Status: " + admin.getStatus());
            System.out.println("  Email Verified: " + admin.isEmailVerified());
            System.out.println("  Password Hash: " + admin.getPassword());
            
            // Test password verification
            String testPassword = "admin123";
            boolean passwordMatch = BCrypt.checkpw(testPassword, admin.getPassword());
            System.out.println("  Password 'admin123' matches: " + passwordMatch);
            
            if (!passwordMatch) {
                System.out.println("❌ Password does not match!");
                System.out.println("Expected password: admin123");
                System.out.println("Stored hash: " + admin.getPassword());
                
                // Generate new hash for debugging
                String newHash = BCrypt.hashpw("admin123", BCrypt.gensalt());
                System.out.println("New hash for 'admin123': " + newHash);
            }
            
        } else {
            System.out.println("❌ Admin user NOT found!");
            System.out.println("Checking if any users exist...");
            
            // Check all users
            try {
                java.sql.Connection conn = com.coursemanagement.util.DatabaseConnection.getConnection();
                java.sql.PreparedStatement stmt = conn.prepareStatement("SELECT username, role, status FROM users");
                java.sql.ResultSet rs = stmt.executeQuery();
                
                System.out.println("All users in database:");
                while (rs.next()) {
                    System.out.println("  - " + rs.getString("username") + " (" + rs.getString("role") + ", " + rs.getString("status") + ")");
                }
                
                rs.close();
                stmt.close();
                conn.close();
                
            } catch (Exception e) {
                System.out.println("Error checking database: " + e.getMessage());
                e.printStackTrace();
            }
        }
    }
}
