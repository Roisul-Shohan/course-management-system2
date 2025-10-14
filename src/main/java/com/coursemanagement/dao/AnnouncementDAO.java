package com.coursemanagement.dao;

import com.coursemanagement.model.Announcement;
import com.coursemanagement.util.DatabaseConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.*;

public class AnnouncementDAO {

    public AnnouncementDAO() {
        // Initialize database connection
    }

    public Announcement save(Announcement announcement) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            if (announcement.getId() == null) {
                // Insert new announcement
                // Get course name for the announcement
                String courseNameQuery = "SELECT id, course_code, course_name FROM courses WHERE id = ?";
                PreparedStatement courseStmt = conn.prepareStatement(courseNameQuery);
                courseStmt.setLong(1, Long.parseLong(announcement.getCourseId()));
                ResultSet courseRs = courseStmt.executeQuery();
                String courseName = "Unknown Course";
                if (courseRs.next()) {
                    courseName = courseRs.getString("course_name");
                    System.out.println("DEBUG AnnouncementDAO: Course lookup for ID " + announcement.getCourseId() + " found:");
                    System.out.println("  - ID: " + courseRs.getLong("id"));
                    System.out.println("  - Code: " + courseRs.getString("course_code"));
                    System.out.println("  - Name: " + courseRs.getString("course_name"));
                } else {
                    System.out.println("DEBUG AnnouncementDAO: No course found with ID: " + announcement.getCourseId());
                }
                courseRs.close();
                courseStmt.close();
                
                String sql = "INSERT INTO announcements (course_id, course_name, teacher_id, teacher_name, title, content, priority, created_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
                pstmt.setLong(1, Long.parseLong(announcement.getCourseId()));
                pstmt.setString(2, announcement.getCourseName() != null ? announcement.getCourseName() : courseName);
                pstmt.setLong(3, Long.parseLong(announcement.getTeacherId()));
                // Get teacher name if not provided
                if (announcement.getTeacherName() == null || announcement.getTeacherName().isEmpty()) {
                    String teacherQuery = "SELECT id, first_name, last_name FROM users WHERE id = ?";
                    PreparedStatement teacherStmt = conn.prepareStatement(teacherQuery);
                    teacherStmt.setLong(1, Long.parseLong(announcement.getTeacherId()));
                    ResultSet teacherRs = teacherStmt.executeQuery();
                    if (teacherRs.next()) {
                        String firstName = teacherRs.getString("first_name");
                        String lastName = teacherRs.getString("last_name");
                        announcement.setTeacherName(firstName + " " + lastName);
                        System.out.println("DEBUG AnnouncementDAO: Found teacher name '" + announcement.getTeacherName() + "' for ID: " + announcement.getTeacherId());
                    } else {
                        announcement.setTeacherName("Unknown Teacher");
                        System.out.println("DEBUG AnnouncementDAO: No teacher found with ID: " + announcement.getTeacherId());
                    }
                    teacherRs.close();
                    teacherStmt.close();
                }
                pstmt.setString(4, announcement.getTeacherName());
                pstmt.setString(5, announcement.getTitle());
                pstmt.setString(6, announcement.getContent());
                pstmt.setString(7, announcement.getPriority() != null ? announcement.getPriority() : (announcement.isUrgent() ? "high" : "medium"));
                pstmt.setTimestamp(8, Timestamp.valueOf(announcement.getCreatedDate()));
                
                pstmt.executeUpdate();
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    announcement.setId(rs.getLong(1));
                }
            } else {
                // Update existing announcement
                String sql = "UPDATE announcements SET course_id=?, course_name=?, teacher_id=?, teacher_name=?, title=?, content=?, priority=? WHERE id=?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setLong(1, Long.parseLong(announcement.getCourseId()));
                pstmt.setString(2, announcement.getCourseName());
                pstmt.setLong(3, Long.parseLong(announcement.getTeacherId()));
                pstmt.setString(4, announcement.getTeacherName());
                pstmt.setString(5, announcement.getTitle());
                pstmt.setString(6, announcement.getContent());
                pstmt.setString(7, announcement.getPriority() != null ? announcement.getPriority() : (announcement.isUrgent() ? "high" : "medium"));
                pstmt.setLong(8, announcement.getId());
                
                pstmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return announcement;
    }

    public List<Announcement> findByCourseId(String courseId) {
        List<Announcement> announcements = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM announcements WHERE course_id = ? ORDER BY created_date DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(courseId));
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Announcement announcement = new Announcement();
                announcement.setId(rs.getLong("id"));
                announcement.setCourseId(String.valueOf(rs.getLong("course_id")));
                // Handle teacher_id safely - it might contain string data
                String teacherId = null;
                try {
                    teacherId = String.valueOf(rs.getLong("teacher_id"));
                } catch (SQLException e) {
                    // If teacher_id contains a string, try to get it as string
                    String teacherIdStr = rs.getString("teacher_id");
                    if (teacherIdStr != null && teacherIdStr.matches("\\d+")) {
                        teacherId = teacherIdStr;
                    } else {
                        System.out.println("DEBUG: Non-numeric teacher_id found: " + teacherIdStr + ", skipping this announcement");
                        continue; // Skip this announcement if teacher_id is invalid
                    }
                }
                
                // Also skip if teacher_id is null or "0"
                if (teacherId == null || "0".equals(teacherId)) {
                    System.out.println("DEBUG: Skipping announcement with teacher_id: " + teacherId + ", title: " + rs.getString("title"));
                    continue;
                }
                announcement.setTeacherId(teacherId);
                // Set course name and teacher name
                String courseName = rs.getString("course_name");
                announcement.setCourseName(courseName != null ? courseName : "Unknown Course");
                String teacherName = rs.getString("teacher_name");
                announcement.setTeacherName(teacherName != null ? teacherName : "Unknown Teacher");
                announcement.setTitle(rs.getString("title"));
                announcement.setContent(rs.getString("content"));
                String priority = rs.getString("priority");
                announcement.setPriority(priority != null ? priority : "medium");
                announcement.setUrgent("high".equalsIgnoreCase(priority));
                Timestamp createdDateTimestamp = rs.getTimestamp("created_date");
                if (createdDateTimestamp != null) {
                    announcement.setCreatedDate(createdDateTimestamp.toLocalDateTime());
                } else {
                    announcement.setCreatedDate(LocalDateTime.now()); // Default to current time if null
                    System.out.println("DEBUG: Null created_date found for announcement ID: " + announcement.getId());
                }
                announcements.add(announcement);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return announcements;
    }

    public List<Announcement> findByTeacherId(String teacherId) {
        List<Announcement> announcements = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM announcements WHERE teacher_id = ? ORDER BY created_date DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(teacherId));
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Announcement announcement = new Announcement();
                announcement.setId(rs.getLong("id"));
                announcement.setCourseId(String.valueOf(rs.getLong("course_id")));
                // Handle teacher_id safely - it might contain string data
                String teacherIdValue = null;
                try {
                    teacherIdValue = String.valueOf(rs.getLong("teacher_id"));
                } catch (SQLException e) {
                    // If teacher_id contains a string, try to get it as string
                    String teacherIdStr = rs.getString("teacher_id");
                    if (teacherIdStr != null && teacherIdStr.matches("\\d+")) {
                        teacherIdValue = teacherIdStr;
                    } else {
                        System.out.println("DEBUG: Non-numeric teacher_id found: " + teacherIdStr + ", skipping this announcement");
                        continue; // Skip this announcement if teacher_id is invalid
                    }
                }
                
                // Also skip if teacher_id is null or "0"
                if (teacherIdValue == null || "0".equals(teacherIdValue)) {
                    System.out.println("DEBUG: Skipping announcement with teacher_id: " + teacherIdValue + ", title: " + rs.getString("title"));
                    continue;
                }
                announcement.setTeacherId(teacherIdValue);
                // Set course name and teacher name
                String courseName = rs.getString("course_name");
                announcement.setCourseName(courseName != null ? courseName : "Unknown Course");
                String teacherName = rs.getString("teacher_name");
                announcement.setTeacherName(teacherName != null ? teacherName : "Unknown Teacher");
                announcement.setTitle(rs.getString("title"));
                announcement.setContent(rs.getString("content"));
                String priority = rs.getString("priority");
                announcement.setPriority(priority != null ? priority : "medium");
                announcement.setUrgent("high".equalsIgnoreCase(priority));
                Timestamp createdDateTimestamp = rs.getTimestamp("created_date");
                if (createdDateTimestamp != null) {
                    announcement.setCreatedDate(createdDateTimestamp.toLocalDateTime());
                } else {
                    announcement.setCreatedDate(LocalDateTime.now()); // Default to current time if null
                    System.out.println("DEBUG: Null created_date found for announcement ID: " + announcement.getId());
                }
                announcements.add(announcement);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return announcements;
    }

    public List<Announcement> findByStudentEnrollment(String studentId) {
        System.out.println("DEBUG AnnouncementDAO: findByStudentEnrollment called with studentId: " + studentId);
        List<Announcement> announcements = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            System.out.println("DEBUG AnnouncementDAO: Database connection established");
            
            // First, check if student has any enrollments
            String enrollmentCheckSql = "SELECT COUNT(*) as enrollment_count FROM course_enrollments WHERE student_id = ? AND status = 'active'";
            PreparedStatement enrollmentStmt = conn.prepareStatement(enrollmentCheckSql);
            enrollmentStmt.setLong(1, Long.parseLong(studentId));
            ResultSet enrollmentRs = enrollmentStmt.executeQuery();
            int enrollmentCount = 0;
            if (enrollmentRs.next()) {
                enrollmentCount = enrollmentRs.getInt("enrollment_count");
            }
            enrollmentRs.close();
            enrollmentStmt.close();
            System.out.println("DEBUG AnnouncementDAO: Student has " + enrollmentCount + " active enrollments");
            
            // Check if there are any announcements at all
            String announcementCountSql = "SELECT COUNT(*) as announcement_count FROM announcements";
            PreparedStatement announcementStmt = conn.prepareStatement(announcementCountSql);
            ResultSet announcementRs = announcementStmt.executeQuery();
            int announcementCount = 0;
            if (announcementRs.next()) {
                announcementCount = announcementRs.getInt("announcement_count");
            }
            announcementRs.close();
            announcementStmt.close();
            System.out.println("DEBUG AnnouncementDAO: Total announcements in database: " + announcementCount);
            
            // Simplified query that works with current schema - get announcements for courses the student is enrolled in
            String sql = "SELECT DISTINCT a.*, c.course_name, c.course_code " +
                        "FROM announcements a " +
                        "JOIN courses c ON a.course_id = c.id " +
                        "JOIN course_enrollments e ON c.id = e.course_id " +
                        "WHERE e.student_id = ? AND e.status = 'active' " +
                        "ORDER BY a.created_date DESC";
            System.out.println("DEBUG AnnouncementDAO: Executing query: " + sql);
            System.out.println("DEBUG AnnouncementDAO: With studentId parameter: " + studentId);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, Long.parseLong(studentId));
            rs = pstmt.executeQuery();
            
            int resultCount = 0;
            while (rs.next()) {
                resultCount++;
                System.out.println("DEBUG AnnouncementDAO: Processing result row " + resultCount);
                Announcement announcement = new Announcement();
                announcement.setId(rs.getLong("id"));
                announcement.setCourseId(String.valueOf(rs.getLong("course_id")));
                announcement.setCourseName(rs.getString("course_name"));
                
                // Handle teacher_id safely - it might contain string data
                String teacherId = null;
                try {
                    teacherId = String.valueOf(rs.getLong("teacher_id"));
                } catch (SQLException e) {
                    // If teacher_id contains a string, try to get it as string
                    String teacherIdStr = rs.getString("teacher_id");
                    if (teacherIdStr != null && teacherIdStr.matches("\\d+")) {
                        teacherId = teacherIdStr;
                    } else {
                        System.out.println("DEBUG: Non-numeric teacher_id found: " + teacherIdStr + ", skipping this announcement");
                        continue; // Skip this announcement if teacher_id is invalid
                    }
                }
                
                // Also skip if teacher_id is null or "0"
                if (teacherId == null || "0".equals(teacherId)) {
                    System.out.println("DEBUG: Skipping announcement with teacher_id: " + teacherId + ", title: " + rs.getString("title"));
                    continue;
                }
                announcement.setTeacherId(teacherId);
                
                // Try to get teacher name from teacher_name column, fallback to teacher_id
                String teacherName = null;
                try {
                    teacherName = rs.getString("teacher_name");
                } catch (SQLException e) {
                    // Column doesn't exist, use teacher_id as fallback
                    teacherName = "Teacher " + teacherId;
                }
                announcement.setTeacherName(teacherName);
                
                announcement.setTitle(rs.getString("title"));
                announcement.setContent(rs.getString("content"));
                String priority = rs.getString("priority");
                announcement.setPriority(priority != null ? priority : "medium");
                announcement.setUrgent("high".equalsIgnoreCase(priority));
                Timestamp createdDateTimestamp = rs.getTimestamp("created_date");
                if (createdDateTimestamp != null) {
                    announcement.setCreatedDate(createdDateTimestamp.toLocalDateTime());
                } else {
                    announcement.setCreatedDate(LocalDateTime.now()); // Default to current time if null
                    System.out.println("DEBUG: Null created_date found for announcement ID: " + announcement.getId());
                }
                announcements.add(announcement);
            }
            System.out.println("DEBUG AnnouncementDAO: Processed " + resultCount + " result rows, returning " + announcements.size() + " announcements");
        } catch (SQLException e) {
            System.err.println("DEBUG AnnouncementDAO: SQL Exception occurred: " + e.getMessage());
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        System.out.println("DEBUG AnnouncementDAO: Returning " + announcements.size() + " announcements for student " + studentId);
        return announcements;
    }

    public List<Announcement> findAll() {
        List<Announcement> announcements = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM announcements ORDER BY created_date DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Announcement announcement = new Announcement();
                announcement.setId(rs.getLong("id"));
                announcement.setCourseId(String.valueOf(rs.getLong("course_id")));
                // Handle teacher_id safely - it might contain string data
                String teacherId = null;
                try {
                    teacherId = String.valueOf(rs.getLong("teacher_id"));
                } catch (SQLException e) {
                    // If teacher_id contains a string, try to get it as string
                    String teacherIdStr = rs.getString("teacher_id");
                    if (teacherIdStr != null && teacherIdStr.matches("\\d+")) {
                        teacherId = teacherIdStr;
                    } else {
                        System.out.println("DEBUG: Non-numeric teacher_id found: " + teacherIdStr + ", skipping this announcement");
                        continue; // Skip this announcement if teacher_id is invalid
                    }
                }
                
                // Also skip if teacher_id is null or "0"
                if (teacherId == null || "0".equals(teacherId)) {
                    System.out.println("DEBUG: Skipping announcement with teacher_id: " + teacherId + ", title: " + rs.getString("title"));
                    continue;
                }
                announcement.setTeacherId(teacherId);
                // Set course name and teacher name
                String courseName = rs.getString("course_name");
                announcement.setCourseName(courseName != null ? courseName : "Unknown Course");
                String teacherName = rs.getString("teacher_name");
                announcement.setTeacherName(teacherName != null ? teacherName : "Unknown Teacher");
                announcement.setTitle(rs.getString("title"));
                announcement.setContent(rs.getString("content"));
                String priority = rs.getString("priority");
                announcement.setPriority(priority != null ? priority : "medium");
                announcement.setUrgent("high".equalsIgnoreCase(priority));
                announcement.setCreatedDate(rs.getTimestamp("created_date").toLocalDateTime());
                announcements.add(announcement);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return announcements;
    }


    public boolean delete(Long id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "DELETE FROM announcements WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setLong(1, id);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return false;
    }
}
