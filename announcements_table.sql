-- Complete database schema for Course Management System

-- Users table (already exists but ensuring it has all fields)
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    department VARCHAR(50),
    role ENUM('ADMIN', 'TEACHER', 'STUDENT') NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    email_verified BOOLEAN DEFAULT FALSE,
    verification_code VARCHAR(10),
    verification_code_expiry TIMESTAMP NULL,
    password_reset_token VARCHAR(255),
    password_reset_expiry TIMESTAMP NULL,
    approved_by VARCHAR(50),
    approved_date TIMESTAMP NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_status (status)
);

-- Courses table (already exists but ensuring it has all fields)
CREATE TABLE IF NOT EXISTS courses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    description TEXT,
    credits INT DEFAULT 3,
    department VARCHAR(50),
    teacher_id VARCHAR(50),
    teacher_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_course_code (course_code),
    INDEX idx_teacher_id (teacher_id),
    INDEX idx_department (department)
);

-- Enrollments table for student-course relationships
CREATE TABLE IF NOT EXISTS enrollments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id VARCHAR(50) NOT NULL,
    course_code VARCHAR(50) NOT NULL,
    enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active', 'dropped') DEFAULT 'active',
    UNIQUE KEY unique_enrollment (student_id, course_code),
    INDEX idx_student_id (student_id),
    INDEX idx_course_code (course_code)
);

-- Announcements table
CREATE TABLE IF NOT EXISTS announcements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    course_id VARCHAR(50) NOT NULL,
    teacher_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    is_urgent BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_course_id (course_id),
    INDEX idx_teacher_id (teacher_id),
    INDEX idx_created_at (created_at)
);

-- Insert default admin user if not exists
INSERT IGNORE INTO users (username, password, email, full_name, role, status, email_verified, registration_date) 
VALUES ('admin', '$2a$10$XDWlZH8PlGOLgj4q9fJEi.kfN6VN0WQkkT1L6W7EfkE8Mv2Zy7Vjm', 'admin@coursemanagement.com', 'System Administrator', 'ADMIN', 'approved', TRUE, NOW());

-- Sample courses data
INSERT IGNORE INTO courses (course_code, course_name, description, credits, department) VALUES 
('CSE_101', 'Introduction to Computer Science', 'Basic concepts of computer science and programming', 3, 'CSE'),
('CSE_201', 'Data Structures and Algorithms', 'Fundamental data structures and algorithmic techniques', 3, 'CSE'),
('MATH_101', 'Calculus I', 'Differential and integral calculus', 4, 'Mathematics'),
('ENG_101', 'English Composition', 'Academic writing and communication skills', 3, 'English');

SELECT 'Database schema created successfully!' as message;
