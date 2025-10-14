package com.coursemanagement.dao;

import com.coursemanagement.model.Course;
import com.coursemanagement.util.DatabaseConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.*;

public class CourseDAO {
    
    public Course save(Course course) {
        if (course.getId() == null) {
            return insert(course);
        } else {
            return update(course);
        }
    }
    
    private Course insert(Course course) {
        String sql = "INSERT INTO courses (course_code, course_name, description, teacher_id, teacher_name, " +
                     "credits, max_students, created_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            statement.setString(1, course.getCourseCode());
            statement.setString(2, course.getCourseName());
            statement.setString(3, course.getDescription());
            if (course.getTeacherId() != null) {
                statement.setLong(4, Long.parseLong(course.getTeacherId()));
            } else {
                statement.setNull(4, Types.BIGINT);
            }
            statement.setString(5, course.getTeacherName());
            statement.setInt(6, course.getCredits());
            statement.setInt(7, course.getMaxStudents());
            statement.setTimestamp(8, course.getCreatedDate() != null ? 
                Timestamp.valueOf(course.getCreatedDate()) : Timestamp.valueOf(LocalDateTime.now()));
            
            int affectedRows = statement.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Creating course failed, no rows affected.");
            }
            
            try (ResultSet generatedKeys = statement.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    course.setId(generatedKeys.getLong(1));
                } else {
                    throw new SQLException("Creating course failed, no ID obtained.");
                }
            }
            
            return course;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error saving course", e);
        }
    }
    
    private Course update(Course course) {
        String sql = "UPDATE courses SET course_code = ?, course_name = ?, description = ?, teacher_id = ?, " +
                     "teacher_name = ?, credits = ?, max_students = ? WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, course.getCourseCode());
            statement.setString(2, course.getCourseName());
            statement.setString(3, course.getDescription());
            if (course.getTeacherId() != null) {
                statement.setLong(4, Long.parseLong(course.getTeacherId()));
            } else {
                statement.setNull(4, Types.BIGINT);
            }
            statement.setString(5, course.getTeacherName());
            statement.setInt(6, course.getCredits());
            statement.setInt(7, course.getMaxStudents());
            statement.setLong(8, course.getId());
            
            statement.executeUpdate();
            return course;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error updating course", e);
        }
    }

    public Course findById(Long id) {
        String sql = "SELECT * FROM courses WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, id);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToCourse(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Course findByCourseCode(String courseCode) {
        String sql = "SELECT * FROM courses WHERE course_code = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, courseCode);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToCourse(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Course> findByTeacherId(String teacherId) {
        String sql = "SELECT * FROM courses WHERE teacher_id = ?";
        List<Course> courses = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, Long.parseLong(teacherId));
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                courses.add(mapResultSetToCourse(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return courses;
    }

    public List<Course> findByStudentId(String studentId) {
        String sql = "SELECT c.* FROM courses c " +
                     "JOIN course_enrollments ce ON c.id = ce.course_id " +
                     "WHERE ce.student_id = ? AND ce.status = 'active'";
        List<Course> courses = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, Long.parseLong(studentId));
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                courses.add(mapResultSetToCourse(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return courses;
    }

    public List<Course> findAll() {
        String sql = "SELECT * FROM courses ORDER BY created_date DESC";
        List<Course> courses = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                courses.add(mapResultSetToCourse(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return courses;
    }
    
    public int getEnrolledStudentCount(Long courseId) {
        String sql = "SELECT COUNT(*) FROM course_enrollments WHERE course_id = ? AND status = 'active'";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, courseId);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return resultSet.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public boolean delete(Long id) {
        String sql = "DELETE FROM courses WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, id);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    private Course mapResultSetToCourse(ResultSet resultSet) throws SQLException {
        Course course = new Course();
        course.setId(resultSet.getLong("id"));
        course.setCourseCode(resultSet.getString("course_code"));
        course.setCourseName(resultSet.getString("course_name"));
        course.setDescription(resultSet.getString("description"));
        
        Long teacherId = resultSet.getLong("teacher_id");
        if (!resultSet.wasNull()) {
            course.setTeacherId(teacherId.toString());
        }
        course.setTeacherName(resultSet.getString("teacher_name"));
        course.setCredits(resultSet.getInt("credits"));
        course.setMaxStudents(resultSet.getInt("max_students"));
        
        Timestamp createdTimestamp = resultSet.getTimestamp("created_date");
        if (createdTimestamp != null) {
            course.setCreatedDate(createdTimestamp.toLocalDateTime());
        }
        
        // Fetch enrolled students for this course
        List<String> enrolledStudents = new ArrayList<>();
        String enrollmentSql = "SELECT student_id FROM course_enrollments WHERE course_id = ? AND status = 'active'";
        try (PreparedStatement enrollmentStmt = resultSet.getStatement().getConnection().prepareStatement(enrollmentSql)) {
            enrollmentStmt.setLong(1, course.getId());
            ResultSet enrollmentRS = enrollmentStmt.executeQuery();
            while (enrollmentRS.next()) {
                enrolledStudents.add(String.valueOf(enrollmentRS.getLong("student_id")));
            }
        } catch (SQLException e) {
            System.err.println("Error fetching enrolled students for course " + course.getId() + ": " + e.getMessage());
        }
        course.setEnrolledStudents(enrolledStudents);
        
        return course;
    }
    
    public boolean enrollStudent(Long courseId, Long studentId) {
        // First check if already enrolled with ANY status (not just active)
        String checkSql = "SELECT status FROM course_enrollments WHERE course_id = ? AND student_id = ?";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement checkStmt = connection.prepareStatement(checkSql)) {
            
            checkStmt.setLong(1, courseId);
            checkStmt.setLong(2, studentId);
            ResultSet rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                String currentStatus = rs.getString("status");
                System.out.println("DEBUG: Student " + studentId + " found in course " + courseId + " with status: " + currentStatus);
                
                if ("active".equals(currentStatus)) {
                    System.out.println("DEBUG: Student is already actively enrolled");
                    return false; // Already actively enrolled
                } else if ("dropped".equals(currentStatus)) {
                    // Re-enroll the student by updating their status to active
                    String updateSql = "UPDATE course_enrollments SET status = 'active', enrollment_date = NOW() WHERE course_id = ? AND student_id = ?";
                    try (PreparedStatement updateStmt = connection.prepareStatement(updateSql)) {
                        updateStmt.setLong(1, courseId);
                        updateStmt.setLong(2, studentId);
                        int rowsAffected = updateStmt.executeUpdate();
                        System.out.println("DEBUG: Re-enrollment update affected " + rowsAffected + " rows");
                        return rowsAffected > 0;
                    }
                }
            }
            
            System.out.println("DEBUG: No existing enrollment found, creating new enrollment for student " + studentId + " in course " + courseId);
            // Insert new enrollment
            String insertSql = "INSERT INTO course_enrollments (course_id, student_id, enrollment_date, status) VALUES (?, ?, NOW(), 'active')";
            try (PreparedStatement insertStmt = connection.prepareStatement(insertSql)) {
                insertStmt.setLong(1, courseId);
                insertStmt.setLong(2, studentId);
                int rowsAffected = insertStmt.executeUpdate();
                System.out.println("DEBUG: New enrollment insert affected " + rowsAffected + " rows");
                return rowsAffected > 0;
            }
        } catch (SQLException e) {
            System.err.println("ERROR: SQL Exception in enrollStudent: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean unenrollStudent(Long courseId, Long studentId) {
        String sql = "UPDATE course_enrollments SET status = 'dropped' WHERE course_id = ? AND student_id = ?";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, courseId);
            statement.setLong(2, studentId);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean isStudentEnrolled(Long courseId, Long studentId) {
        String sql = "SELECT COUNT(*) FROM course_enrollments WHERE course_id = ? AND student_id = ? AND status = 'active'";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, courseId);
            statement.setLong(2, studentId);
            ResultSet rs = statement.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
