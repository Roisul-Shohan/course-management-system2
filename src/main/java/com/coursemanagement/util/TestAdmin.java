package com.coursemanagement.util;

import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.User;
import org.mindrot.jbcrypt.BCrypt;

public class TestAdmin {
    public static void main(String[] args) {
        System.out.println("Testing admin user...");
        
        UserDAO userDAO = new UserDAO();
        User admin = userDAO.findByUsername("admin");
        
        if (admin == null) {
            System.out.println("❌ Admin user NOT FOUND in database!");
            
            // Create admin user manually
            System.out.println("Creating admin user...");
            User newAdmin = new User();
            newAdmin.setUsername("admin");
            newAdmin.setPassword(BCrypt.hashpw("admin123", BCrypt.gensalt()));
            newAdmin.setEmail("admin@coursemanagement.com");
            newAdmin.setFullName("System Administrator");
            newAdmin.setRole("ADMIN");
            newAdmin.setStatus("approved");
            newAdmin.setEmailVerified(true);
            
            try {
                userDAO.save(newAdmin);
                System.out.println("✅ Admin user created successfully!");
            } catch (Exception e) {
                System.err.println("❌ Failed to create admin user: " + e.getMessage());
                e.printStackTrace();
            }
        } else {
            System.out.println("✅ Admin user found!");
            System.out.println("Username: " + admin.getUsername());
            System.out.println("Email: " + admin.getEmail());
            System.out.println("Full Name: " + admin.getFullName());
            System.out.println("Role: " + admin.getRole());
            System.out.println("Status: " + admin.getStatus());
            System.out.println("Email Verified: " + admin.isEmailVerified());
            
            // Test password
            boolean passwordMatch = BCrypt.checkpw("admin123", admin.getPassword());
            System.out.println("Password 'admin123' matches: " + passwordMatch);
            
            if (!passwordMatch) {
                System.out.println("❌ Password doesn't match! Fixing...");
                admin.setPassword(BCrypt.hashpw("admin123", BCrypt.gensalt()));
                userDAO.save(admin);
                System.out.println("✅ Password fixed!");
            }
        }
    }
}
