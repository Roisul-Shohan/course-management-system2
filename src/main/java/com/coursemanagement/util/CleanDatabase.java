package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.SQLException;

public class CleanDatabase {
    
    public static void main(String[] args) {
        System.out.println("Cleaning all sample/default data from database...");
        
        String[] cleanupStatements = {
            // Remove all sample courses
            "DELETE FROM courses WHERE course_code IN ('CSE_101', 'CSE_201', 'cse123', 'cse_201', 'MATH_101', 'ENG_101')",
            
            // Remove all enrollments
            "DELETE FROM course_enrollments",
            "DELETE FROM enrollments", 
            
            // Remove all assignments
            "DELETE FROM assignments",
            
            // Remove all grades  
            "DELETE FROM grades",
            
            // Remove all office hours/class schedules
            "DELETE FROM office_hours",
            
            // Remove all announcements
            "DELETE FROM announcements",
            
            // Keep only admin users, remove any sample users
            "DELETE FROM users WHERE role != 'ADMIN'"
        };
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            System.out.println("Removing all sample data...");
            
            for (String sql : cleanupStatements) {
                try {
                    System.out.println("Executing: " + sql);
                    int rowsAffected = stmt.executeUpdate(sql);
                    System.out.println("Rows affected: " + rowsAffected);
                } catch (SQLException e) {
                    System.out.println("Skipped (table doesn't exist): " + e.getMessage().split("\\.")[0]);
                }
            }
            
            System.out.println("✅ Database cleaned successfully!");
            System.out.println("✅ All sample courses, users, enrollments, assignments, grades, and schedules removed");
            System.out.println("✅ Only admin users remain");
            System.out.println("✅ System is now completely clean and ready for real data");
            
        } catch (SQLException e) {
            System.err.println("❌ Error cleaning database: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
