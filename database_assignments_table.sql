-- Add assignments table to the database
USE course_management;

CREATE TABLE IF NOT EXISTS assignments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    course_id VARCHAR(20) NOT NULL,
    teacher_id VARCHAR(20) NOT NULL,
    title VARCHAR(500) NOT NULL,
    description TEXT NOT NULL,
    due_date DATETIME NOT NULL,
    max_points INT DEFAULT 100,
    submission_type VARCHAR(50) DEFAULT 'online',
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_assignments_course (course_id),
    INDEX idx_assignments_teacher (teacher_id)
);
