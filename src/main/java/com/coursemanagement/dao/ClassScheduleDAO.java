package com.coursemanagement.dao;

import com.coursemanagement.model.ClassSchedule;
import com.coursemanagement.util.DatabaseConnection;

import java.sql.*;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class ClassScheduleDAO {

    public List<ClassSchedule> findByTeacherId(String teacherId) {
        List<ClassSchedule> schedules = new ArrayList<>();
        String sql = "SELECT s.*, c.course_name FROM class_schedules s LEFT JOIN courses c ON s.course_id = c.id WHERE s.teacher_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setLong(1, Long.parseLong(teacherId));
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                ClassSchedule schedule = new ClassSchedule();
                schedule.setId(rs.getLong("id"));
                schedule.setCourseId(rs.getLong("course_id"));
                schedule.setCourseName(rs.getString("course_name"));
                schedule.setTeacherId(rs.getLong("teacher_id"));
                schedule.setDayOfWeek(rs.getString("day_of_week"));
                schedule.setStartTime(rs.getTime("start_time").toLocalTime());
                schedule.setEndTime(rs.getTime("end_time").toLocalTime());
                schedule.setLocation(rs.getString("location"));
                
                // Get created_date if it exists
                try {
                    Timestamp createdTimestamp = rs.getTimestamp("created_date");
                    if (createdTimestamp != null) {
                        schedule.setCreatedDate(createdTimestamp.toLocalDateTime());
                    }
                } catch (SQLException e) {
                    System.out.println("DEBUG: created_date column not found in class_schedules table");
                    // If created_date doesn't exist, it will remain null
                }
                
                schedules.add(schedule);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return schedules;
    }


    public boolean delete(Long scheduleId) {
        String sql = "DELETE FROM class_schedules WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setLong(1, scheduleId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public ClassSchedule save(ClassSchedule schedule) {
        String sql = "INSERT INTO class_schedules (teacher_id, course_id, day_of_week, start_time, end_time, location, created_date) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setLong(1, schedule.getTeacherId());
            stmt.setLong(2, schedule.getCourseId());
            stmt.setString(3, schedule.getDayOfWeek());
            stmt.setTime(4, Time.valueOf(schedule.getStartTime()));
            stmt.setTime(5, Time.valueOf(schedule.getEndTime()));
            stmt.setString(6, schedule.getLocation());
            stmt.setTimestamp(7, Timestamp.valueOf(schedule.getCreatedDate()));
            
            int rowsAffected = stmt.executeUpdate();
            if (rowsAffected > 0) {
                ResultSet generatedKeys = stmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    schedule.setId(generatedKeys.getLong(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return schedule;
    }
}
