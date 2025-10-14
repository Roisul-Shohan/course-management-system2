package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.SQLException;

public class DatabaseSetup {
    
    public static void main(String[] args) {
        System.out.println("Setting up database schema...");
        
        // First drop existing tables to ensure clean schema
        String[] dropTableStatements = {
            "DROP TABLE IF EXISTS grades",
            "DROP TABLE IF EXISTS course_enrollments", 
            "DROP TABLE IF EXISTS announcements",
            "DROP TABLE IF EXISTS enrollments",
            "DROP TABLE IF EXISTS courses",
            "DROP TABLE IF EXISTS users"
        };
        
        String[] createTableStatements = {
            // Users table
            "CREATE TABLE IF NOT EXISTS users (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "username VARCHAR(50) UNIQUE NOT NULL, " +
            "password VARCHAR(255) NOT NULL, " +
            "email VARCHAR(100) UNIQUE NOT NULL, " +
            "full_name VARCHAR(100) NOT NULL, " +
            "phone VARCHAR(15), " +
            "department VARCHAR(50), " +
            "role ENUM('ADMIN', 'TEACHER', 'STUDENT') NOT NULL, " +
            "status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending', " +
            "email_verified BOOLEAN DEFAULT FALSE, " +
            "verification_code VARCHAR(10), " +
            "verification_code_expiry TIMESTAMP NULL, " +
            "password_reset_token VARCHAR(255), " +
            "password_reset_expiry TIMESTAMP NULL, " +
            "approved_by VARCHAR(50), " +
            "approved_date TIMESTAMP NULL, " +
            "registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "INDEX idx_username (username), " +
            "INDEX idx_email (email), " +
            "INDEX idx_role (role), " +
            "INDEX idx_status (status)" +
            ")",
            
            // Courses table
            "CREATE TABLE IF NOT EXISTS courses (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "course_code VARCHAR(20) UNIQUE NOT NULL, " +
            "course_name VARCHAR(100) NOT NULL, " +
            "description TEXT, " +
            "credits INT DEFAULT 3, " +
            "department VARCHAR(50), " +
            "teacher_id BIGINT, " +
            "teacher_name VARCHAR(100), " +
            "max_students INT DEFAULT 50, " +
            "created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "INDEX idx_course_code (course_code), " +
            "INDEX idx_teacher_id (teacher_id), " +
            "INDEX idx_department (department)" +
            ")",
            
            // Enrollments table
            "CREATE TABLE IF NOT EXISTS enrollments (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "student_id VARCHAR(50) NOT NULL, " +
            "course_code VARCHAR(50) NOT NULL, " +
            "enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "status ENUM('active', 'dropped') DEFAULT 'active', " +
            "UNIQUE KEY unique_enrollment (student_id, course_code), " +
            "INDEX idx_student_id (student_id), " +
            "INDEX idx_course_code (course_code)" +
            ")",
            
            // Course enrollments table for relational mapping
            "CREATE TABLE IF NOT EXISTS course_enrollments (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "course_id BIGINT NOT NULL, " +
            "student_id BIGINT NOT NULL, " +
            "enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "status ENUM('active', 'dropped') DEFAULT 'active', " +
            "grade VARCHAR(5), " +
            "UNIQUE KEY unique_course_enrollment (course_id, student_id), " +
            "INDEX idx_course_id (course_id), " +
            "INDEX idx_student_id (student_id), " +
            "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE" +
            ")",
            
            // Announcements table
            "CREATE TABLE IF NOT EXISTS announcements (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "course_id VARCHAR(50) NOT NULL, " +
            "teacher_id VARCHAR(50) NOT NULL, " +
            "title VARCHAR(255) NOT NULL, " +
            "content TEXT NOT NULL, " +
            "is_urgent BOOLEAN DEFAULT FALSE, " +
            "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "INDEX idx_course_id (course_id), " +
            "INDEX idx_teacher_id (teacher_id), " +
            "INDEX idx_created_at (created_at)" +
            ")",
            
            // Grades table
            "CREATE TABLE IF NOT EXISTS grades (" +
            "id BIGINT AUTO_INCREMENT PRIMARY KEY, " +
            "student_id BIGINT NOT NULL, " +
            "course_id BIGINT NOT NULL, " +
            "teacher_id BIGINT NOT NULL, " +
            "assignment_name VARCHAR(100), " +
            "grade VARCHAR(10), " +
            "points_earned DECIMAL(5,2), " +
            "points_possible DECIMAL(5,2), " +
            "grade_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
            "comments TEXT, " +
            "UNIQUE KEY unique_student_assignment (student_id, course_id, assignment_name), " +
            "INDEX idx_student_id (student_id), " +
            "INDEX idx_course_id (course_id), " +
            "INDEX idx_teacher_id (teacher_id), " +
            "FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE" +
            ")",
            
            // Insert default admin user (password: admin123)
            "INSERT IGNORE INTO users (username, password, email, full_name, role, status, email_verified, registration_date) " +
            "VALUES ('admin', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@coursemanagement.com', 'System Administrator', 'ADMIN', 'approved', TRUE, NOW())",
            
            // Sample courses with departments
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('CSE_101', 'Introduction to Computer Science', 'Basic concepts of computer science and programming', 3, 'Computer Science', 50)",
            
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('CSE_201', 'Data Structures and Algorithms', 'Fundamental data structures and algorithmic techniques', 3, 'Computer Science', 45)",
            
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('cse123', 'Advanced Programming', 'Advanced programming concepts and software engineering', 4, 'Computer Science', 40)",
            
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('cse_201', 'Database Systems', 'Database design, SQL, and database management', 3, 'Computer Science', 35)",
            
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('MATH_101', 'Calculus I', 'Differential and integral calculus', 4, 'Mathematics', 60)",
            
            "INSERT IGNORE INTO courses (course_code, course_name, description, credits, department, max_students) VALUES " +
            "('ENG_101', 'English Composition', 'Academic writing and communication skills', 3, 'English', 30)"
        };
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Drop existing tables first
            System.out.println("Dropping existing tables...");
            for (String sql : dropTableStatements) {
                System.out.println("Executing: " + sql);
                stmt.execute(sql);
            }
            
            // Create new tables with correct schema
            System.out.println("Creating new tables...");
            for (String sql : createTableStatements) {
                System.out.println("Executing: " + sql.substring(0, Math.min(50, sql.length())) + "...");
                stmt.execute(sql);
            }
            
            System.out.println("✅ Database schema setup completed successfully!");
            
        } catch (SQLException e) {
            System.err.println("❌ Error setting up database: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
