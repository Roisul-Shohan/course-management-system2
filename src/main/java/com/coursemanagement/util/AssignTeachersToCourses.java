package com.coursemanagement.util;

import com.coursemanagement.util.DatabaseConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AssignTeachersToCourses {
    
    public static void main(String[] args) {
        System.out.println("Assigning teachers to courses...");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // First, let's see what teachers exist
            System.out.println("Finding existing teachers...");
            String findTeachersSQL = "SELECT id, username, full_name FROM users WHERE role = 'TEACHER' AND status = 'approved'";
            PreparedStatement findTeachersStmt = conn.prepareStatement(findTeachersSQL);
            ResultSet teachersRs = findTeachersStmt.executeQuery();
            
            System.out.println("Available teachers:");
            boolean hasTeachers = false;
            while (teachersRs.next()) {
                hasTeachers = true;
                System.out.println("- ID: " + teachersRs.getInt("id") + 
                                 ", Username: " + teachersRs.getString("username") + 
                                 ", Name: " + teachersRs.getString("full_name"));
            }
            
            if (!hasTeachers) {
                System.out.println("❌ No approved teachers found. Creating a sample teacher first...");
                
                // Create a sample teacher
                String createTeacherSQL = "INSERT INTO users (username, password, email, full_name, role, status, email_verified) VALUES " +
                                        "('teacher1', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher1@coursemanagement.com', 'Dr. Jane Smith', 'TEACHER', 'approved', TRUE)";
                PreparedStatement createTeacherStmt = conn.prepareStatement(createTeacherSQL);
                createTeacherStmt.executeUpdate();
                System.out.println("✅ Sample teacher created: username='teacher1', password='admin123'");
                
                // Create another teacher
                String createTeacher2SQL = "INSERT INTO users (username, password, email, full_name, role, status, email_verified) VALUES " +
                                        "('teacher2', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'teacher2@coursemanagement.com', 'Prof. John Doe', 'TEACHER', 'approved', TRUE)";
                PreparedStatement createTeacher2Stmt = conn.prepareStatement(createTeacher2SQL);
                createTeacher2Stmt.executeUpdate();
                System.out.println("✅ Second sample teacher created: username='teacher2', password='admin123'");
            }
            
            // Now assign courses to teachers
            System.out.println("\\nAssigning courses to teachers...");
            
            // Assign CSE_101 to teacher1
            String assignSQL1 = "UPDATE courses SET teacher_id = ?, teacher_name = ? WHERE course_code = ?";
            PreparedStatement assignStmt1 = conn.prepareStatement(assignSQL1);
            assignStmt1.setString(1, "teacher1");
            assignStmt1.setString(2, "teacher1");  // Using username as teacher_name for consistency
            assignStmt1.setString(3, "CSE_101");
            int updated1 = assignStmt1.executeUpdate();
            if (updated1 > 0) {
                System.out.println("✅ CSE_101 assigned to teacher1");
            }
            
            // Assign CSE_201 to teacher1  
            PreparedStatement assignStmt2 = conn.prepareStatement(assignSQL1);
            assignStmt2.setString(1, "teacher1");
            assignStmt2.setString(2, "teacher1");
            assignStmt2.setString(3, "CSE_201");
            int updated2 = assignStmt2.executeUpdate();
            if (updated2 > 0) {
                System.out.println("✅ CSE_201 assigned to teacher1");
            }
            
            // Assign MATH_101 to teacher2
            PreparedStatement assignStmt3 = conn.prepareStatement(assignSQL1);
            assignStmt3.setString(1, "teacher2");
            assignStmt3.setString(2, "teacher2");
            assignStmt3.setString(3, "MATH_101");
            int updated3 = assignStmt3.executeUpdate();
            if (updated3 > 0) {
                System.out.println("✅ MATH_101 assigned to teacher2");
            }
            
            // Assign ENG_101 to teacher2
            PreparedStatement assignStmt4 = conn.prepareStatement(assignSQL1);
            assignStmt4.setString(1, "teacher2");
            assignStmt4.setString(2, "teacher2");
            assignStmt4.setString(3, "ENG_101");
            int updated4 = assignStmt4.executeUpdate();
            if (updated4 > 0) {
                System.out.println("✅ ENG_101 assigned to teacher2");
            }
            
            System.out.println("\\n✅ Course assignment completed successfully!");
            
            // Verify assignments
            System.out.println("\\nVerifying assignments:");
            String verifySQL = "SELECT course_code, course_name, teacher_name FROM courses WHERE teacher_name IS NOT NULL";
            PreparedStatement verifyStmt = conn.prepareStatement(verifySQL);
            ResultSet verifyRs = verifyStmt.executeQuery();
            
            while (verifyRs.next()) {
                System.out.println("- " + verifyRs.getString("course_code") + " (" + 
                                 verifyRs.getString("course_name") + ") -> " + 
                                 verifyRs.getString("teacher_name"));
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error assigning teachers to courses: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
