-- Create database if not exists
CREATE DATABASE IF NOT EXISTS course_management;
USE course_management;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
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
    verification_code_expiry TIMESTAMP NULL,
    password_reset_token VARCHAR(100),
    password_reset_expiry TIMESTAMP NULL,
    approved_by VARCHAR(50),
    approved_date TIMESTAMP NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create courses table
CREATE TABLE IF NOT EXISTS courses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    description TEXT,
    credits INT DEFAULT 3,
    max_students INT DEFAULT 50,
    teacher_id VARCHAR(50),
    teacher_name VARCHAR(100),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert admin user
INSERT IGNORE INTO users (username, password, email, full_name, role, status, email_verified, approved_by, approved_date) 
VALUES ('admin', '$2a$10$8c8uEIGN9qBl4L4/CK.dce7FoqC.8HnzEjKTmz8WKZz8WKZz8WKZz8', 'admin@coursemanagement.com', 'System Administrator', 'admin', 'approved', TRUE, 'system', NOW());

-- Insert a test teacher user (pending approval)
INSERT IGNORE INTO users (username, password, email, full_name, phone, department, role, status, email_verified) 
VALUES ('teacher1', '$2a$10$hashedpassword', 'teacher1@example.com', 'John Doe', '123-456-7890', 'Computer Science', 'teacher', 'pending', TRUE);

-- Insert another test teacher user (pending approval)
INSERT IGNORE INTO users (username, password, email, full_name, phone, department, role, status, email_verified) 
VALUES ('teacher2', '$2a$10$hashedpassword', 'teacher2@example.com', 'Jane Smith', '123-456-7891', 'Mathematics', 'teacher', 'pending', TRUE);

-- Insert a test student user (pending approval)
INSERT IGNORE INTO users (username, password, email, full_name, phone, department, role, status, email_verified) 
VALUES ('student1', '$2a$10$hashedpassword', 'student1@example.com', 'Alice Johnson', '123-456-7892', 'Computer Science', 'student', 'pending', TRUE);
