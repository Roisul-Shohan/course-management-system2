-- Course Management System Database Setup
CREATE DATABASE IF NOT EXISTS course_management_system;
USE course_management_system;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    department VARCHAR(100),
    role ENUM('admin', 'teacher', 'student') NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    email_verified BOOLEAN DEFAULT FALSE,
    verification_code VARCHAR(10),
    verification_code_expiry DATETIME,
    password_reset_token VARCHAR(100),
    password_reset_expiry DATETIME,
    approved_by VARCHAR(50),
    approved_date DATETIME,
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Ensure email uniqueness across all records
    UNIQUE KEY unique_email (email),
    INDEX idx_email (email),
    INDEX idx_password_reset_token (password_reset_token)
);

-- Courses table
CREATE TABLE IF NOT EXISTS courses (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    description TEXT,
    teacher_id BIGINT,
    teacher_name VARCHAR(100),
    department VARCHAR(100),
    credits INT NOT NULL,
    max_students INT DEFAULT 50,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Course enrollments table
CREATE TABLE IF NOT EXISTS course_enrollments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    course_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    enrollment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active', 'dropped') DEFAULT 'active',
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_enrollment (course_id, student_id)
);

-- Announcements table
CREATE TABLE IF NOT EXISTS announcements (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    course_id BIGINT NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    teacher_id BIGINT NOT NULL,
    teacher_name VARCHAR(100) NOT NULL,
    title VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,
    priority ENUM('high', 'medium', 'low') DEFAULT 'medium',
    email_sent BOOLEAN DEFAULT FALSE,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Class schedules table
CREATE TABLE IF NOT EXISTS class_schedules (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    teacher_id BIGINT NOT NULL,
    course_id BIGINT,
    day_of_week VARCHAR(20) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    location VARCHAR(255),
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- Only create the admin user initially - no default courses
INSERT INTO users (username, password, email, full_name, role, status, email_verified, registration_date) 
VALUES ('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMye.Uo0yCQRjbGbD7mqphGSSqb83MS6E1W', 'admin@coursemanagement.com', 'System Administrator', 'admin', 'approved', TRUE, NOW())
ON DUPLICATE KEY UPDATE username = username;

-- No default courses - admin will create courses as needed

-- Create indexes for better performance
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_email_verified ON users(email_verified);
CREATE INDEX idx_courses_teacher ON courses(teacher_id);
CREATE INDEX idx_announcements_course ON announcements(course_id);
CREATE INDEX idx_announcements_teacher ON announcements(teacher_id);
CREATE INDEX idx_enrollments_course ON course_enrollments(course_id);
CREATE INDEX idx_enrollments_student ON course_enrollments(student_id);
CREATE INDEX idx_class_schedules_teacher ON class_schedules(teacher_id);
CREATE INDEX idx_class_schedules_course ON class_schedules(course_id);
