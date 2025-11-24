package com.coursemanagement.util;

import org.mindrot.jbcrypt.BCrypt;

import io.github.cdimascio.dotenv.Dotenv;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class AddAdminUser {
    
    public static void main(String[] args) {
        System.out.println("Adding admin user to existing database...");

        Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();
        String adminUsername = dotenv.get("ADMIN_USERNAME", "admin");
        String adminPassword = dotenv.get("ADMIN_PASSWORD", "admin123");

        try (Connection conn = DatabaseConnection.getConnection()) {

            // Hash the password from environment variables
            String hashedPassword = BCrypt.hashpw(adminPassword, BCrypt.gensalt());
            
            String sql = "INSERT INTO users (username, password, email, full_name, role, status, email_verified, registration_date) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, NOW()) " +
                        "ON DUPLICATE KEY UPDATE password = VALUES(password)";
            
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, adminUsername);
            stmt.setString(2, hashedPassword);
            stmt.setString(3, "admin@coursemanagement.com");
            stmt.setString(4, "System Administrator");
            stmt.setString(5, "ADMIN");
            stmt.setString(6, "approved");
            stmt.setBoolean(7, true);

            int result = stmt.executeUpdate();

            if (result > 0) {
                System.out.println("✅ Admin user added successfully!");
                System.out.println("Username: " + adminUsername);
                System.out.println("Password: " + adminPassword);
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
