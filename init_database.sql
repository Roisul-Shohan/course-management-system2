-- Course Management System - Database Initialization
-- Run this script to set up the MySQL database

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS course_management_system;
USE course_management_system;

-- Source the main database setup
SOURCE database_setup.sql;

-- Verify the setup
SELECT 'Database setup completed successfully!' as Status;
SELECT COUNT(*) as AdminUserCount FROM users WHERE role = 'admin';
SELECT COUNT(*) as TotalTables FROM information_schema.tables WHERE table_schema = 'course_management_system';
