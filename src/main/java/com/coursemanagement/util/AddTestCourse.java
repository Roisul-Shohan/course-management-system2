package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import com.coursemanagement.util.DatabaseConnection;

public class AddTestCourse {
    public static void main(String[] args) {
        System.out.println("=== ADDING TEST COURSE ===");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            String sql = "INSERT INTO courses (course_code, course_name, description, credits, teacher_id, teacher_name) VALUES (?, ?, ?, ?, ?, ?)";
            
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, "MATH_101");
                stmt.setString(2, "Calculus I");
                stmt.setString(3, "Introduction to differential and integral calculus");
                stmt.setInt(4, 4);
                stmt.setString(5, "57");  // Shohaan's ID
                stmt.setString(6, "Roisul islam Shohan");
                
                int result = stmt.executeUpdate();
                if (result > 0) {
                    System.out.println("✅ Successfully added test course: MATH_101 - Calculus I");
                } else {
                    System.out.println("❌ Failed to add test course");
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
