package com.coursemanagement.dao;

import com.coursemanagement.model.Assignment;
import com.coursemanagement.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AssignmentDAO {

    public List<Assignment> findByTeacherId(String teacherId) {
        List<Assignment> assignments = new ArrayList<>();
        String sql = "SELECT a.id, a.course_id, a.teacher_id, a.title, a.description, a.due_date, a.submission_type, a.created_date, c.course_name FROM assignments a LEFT JOIN courses c ON a.course_id = c.id WHERE a.teacher_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, teacherId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Assignment assignment = new Assignment();
                assignment.setId(rs.getLong("id"));
                assignment.setCourseId(rs.getString("course_id"));
                assignment.setCourseName(rs.getString("course_name"));
                assignment.setTeacherId(rs.getString("teacher_id"));
                assignment.setTitle(rs.getString("title"));
                assignment.setDescription(rs.getString("description"));
                assignment.setDueDate(rs.getTimestamp("due_date").toLocalDateTime());
                assignment.setMaxPoints(100); // Default value
                assignment.setSubmissionType(rs.getString("submission_type"));
                assignment.setCreatedDate(rs.getTimestamp("created_date").toLocalDateTime());
                assignments.add(assignment);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return assignments;
    }

    public List<Assignment> findAll() {
        List<Assignment> assignments = new ArrayList<>();
        String sql = "SELECT a.*, c.course_name FROM assignments a LEFT JOIN courses c ON a.course_id = c.id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Assignment assignment = new Assignment();
                assignment.setId(rs.getLong("id"));
                assignment.setCourseId(rs.getString("course_id"));
                assignment.setCourseName(rs.getString("course_name"));
                assignment.setTeacherId(rs.getString("teacher_id"));
                assignment.setTitle(rs.getString("title"));
                assignment.setDescription(rs.getString("description"));
                assignment.setDueDate(rs.getTimestamp("due_date").toLocalDateTime());
                assignment.setMaxPoints(rs.getInt("max_points"));
                assignment.setSubmissionType(rs.getString("submission_type"));
                assignment.setCreatedDate(rs.getTimestamp("created_date").toLocalDateTime());
                assignments.add(assignment);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return assignments;
    }


    public boolean delete(Long assignmentId) {
        String sql = "DELETE FROM assignments WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setLong(1, assignmentId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Assignment save(Assignment assignment) {
        String sql = "INSERT INTO assignments (course_id, teacher_id, title, description, due_date, submission_type, created_date) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, assignment.getCourseId());
            stmt.setString(2, assignment.getTeacherId());
            stmt.setString(3, assignment.getTitle());
            stmt.setString(4, assignment.getDescription());
            stmt.setTimestamp(5, Timestamp.valueOf(assignment.getDueDate()));
            stmt.setString(6, assignment.getSubmissionType());
            stmt.setTimestamp(7, Timestamp.valueOf(assignment.getCreatedDate()));
            
            int rowsAffected = stmt.executeUpdate();
            if (rowsAffected > 0) {
                ResultSet generatedKeys = stmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    assignment.setId(generatedKeys.getLong(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return assignment;
    }
}
