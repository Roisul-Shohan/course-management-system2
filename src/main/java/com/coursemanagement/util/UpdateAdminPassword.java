package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class UpdateAdminPassword {
    
    public static void main(String[] args) {
        System.out.println("Updating admin password...");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            String sql = "UPDATE users SET password = ? WHERE username = 'admin'";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                // BCrypt hash of "admin123"
                stmt.setString(1, "$2a$10$16QoQPzlOVo9pR/0aZ3tx.SkNlR0AC3s3J7ScF9yMeZQ41hVKFm06");
                
                int rowsUpdated = stmt.executeUpdate();
                System.out.println("✅ Updated " + rowsUpdated + " admin password(s)");
                
                if (rowsUpdated == 0) {
                    System.out.println("⚠️ No admin user found to update");
                }
            }
        } catch (SQLException e) {
            System.err.println("❌ Error updating admin password: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
