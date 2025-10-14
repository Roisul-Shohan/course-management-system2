package com.coursemanagement.util;

import org.mindrot.jbcrypt.BCrypt;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class AddAdminUser {
    
    public static void main(String[] args) {
        System.out.println("Adding admin user to existing database...");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // Hash the password "admin123" 
            String password = "admin123";
            String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());
            
            String sql = "INSERT INTO users (username, password, email, full_name, role, status, email_verified, registration_date) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, NOW()) " +
                        "ON DUPLICATE KEY UPDATE password = VALUES(password)";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, "admin");
            stmt.setString(2, hashedPassword);
            stmt.setString(3, "admin@coursemanagement.com");
            stmt.setString(4, "System Administrator");
            stmt.setString(5, "ADMIN");
            stmt.setString(6, "approved");
            stmt.setBoolean(7, true);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                System.out.println("✅ Admin user added successfully!");
                System.out.println("Username: admin");
                System.out.println("Password: admin123");
                System.out.println("Email: admin@coursemanagement.com");
            } else {
                System.out.println("❌ Failed to add admin user");
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Database error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
