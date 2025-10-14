package com.coursemanagement.debug;

import com.coursemanagement.util.DatabaseConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet("/debug/database")
public class DatabaseDebugServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<html><head><title>Database Debug Info</title></head><body>");
        out.println("<h1>Database Debug Information</h1>");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // Show all courses
            out.println("<h2>All Courses:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>ID</th><th>Course Code</th><th>Course Name</th><th>Teacher ID</th><th>Teacher Name</th><th>Credits</th></tr>");
            
            String coursesQuery = "SELECT * FROM courses ORDER BY id";
            PreparedStatement stmt = conn.prepareStatement(coursesQuery);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                out.println("<tr>");
                out.println("<td>" + rs.getLong("id") + "</td>");
                out.println("<td>" + rs.getString("course_code") + "</td>");
                out.println("<td>" + rs.getString("course_name") + "</td>");
                out.println("<td>" + rs.getLong("teacher_id") + "</td>");
                out.println("<td>" + rs.getString("teacher_name") + "</td>");
                out.println("<td>" + rs.getInt("credits") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
            // Show all users (teachers)
            out.println("<h2>All Teachers:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>ID</th><th>Username</th><th>Full Name</th><th>Role</th></tr>");
            
            String teachersQuery = "SELECT * FROM users WHERE role = 'TEACHER' ORDER BY id";
            PreparedStatement teacherStmt = conn.prepareStatement(teachersQuery);
            ResultSet teacherRs = teacherStmt.executeQuery();
            
            while (teacherRs.next()) {
                out.println("<tr>");
                out.println("<td>" + teacherRs.getLong("id") + "</td>");
                out.println("<td>" + teacherRs.getString("username") + "</td>");
                out.println("<td>" + teacherRs.getString("full_name") + "</td>");
                out.println("<td>" + teacherRs.getString("role") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
            // Show course enrollments
            out.println("<h2>Course Enrollments:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>Course ID</th><th>Course Name</th><th>Student ID</th><th>Student Name</th><th>Status</th></tr>");
            
            String enrollmentsQuery = "SELECT e.course_id, c.course_name, e.student_id, u.full_name, e.status " +
                                    "FROM course_enrollments e " +
                                    "JOIN courses c ON e.course_id = c.id " +
                                    "JOIN users u ON e.student_id = u.id " +
                                    "ORDER BY e.course_id, u.full_name";
            PreparedStatement enrollStmt = conn.prepareStatement(enrollmentsQuery);
            ResultSet enrollRs = enrollStmt.executeQuery();
            
            while (enrollRs.next()) {
                out.println("<tr>");
                out.println("<td>" + enrollRs.getLong("course_id") + "</td>");
                out.println("<td>" + enrollRs.getString("course_name") + "</td>");
                out.println("<td>" + enrollRs.getLong("student_id") + "</td>");
                out.println("<td>" + enrollRs.getString("full_name") + "</td>");
                out.println("<td>" + enrollRs.getString("status") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
            // Show class schedules
            out.println("<h2>Class Schedules:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>ID</th><th>Teacher ID</th><th>Day</th><th>Start Time</th><th>End Time</th><th>Location</th><th>Created Date</th></tr>");
            
            String schedulesQuery = "SELECT * FROM class_schedules ORDER BY teacher_id, day_of_week";
            PreparedStatement scheduleStmt = conn.prepareStatement(schedulesQuery);
            ResultSet scheduleRs = scheduleStmt.executeQuery();
            
            while (scheduleRs.next()) {
                out.println("<tr>");
                out.println("<td>" + scheduleRs.getLong("id") + "</td>");
                out.println("<td>" + scheduleRs.getLong("teacher_id") + "</td>");
                out.println("<td>" + scheduleRs.getString("day_of_week") + "</td>");
                out.println("<td>" + scheduleRs.getString("start_time") + "</td>");
                out.println("<td>" + scheduleRs.getString("end_time") + "</td>");
                out.println("<td>" + scheduleRs.getString("location") + "</td>");
                out.println("<td>" + scheduleRs.getTimestamp("created_date") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
            // Show announcements
            out.println("<h2>Announcements:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>ID</th><th>Course ID</th><th>Course Name</th><th>Teacher ID</th><th>Title</th><th>Content</th><th>Created At</th></tr>");
            
            String announcementsQuery = "SELECT a.*, c.course_name FROM announcements a " +
                                      "LEFT JOIN courses c ON a.course_id = c.id " +
                                      "ORDER BY a.created_at DESC LIMIT 10";
            PreparedStatement announceStmt = conn.prepareStatement(announcementsQuery);
            ResultSet announceRs = announceStmt.executeQuery();
            
            while (announceRs.next()) {
                out.println("<tr>");
                out.println("<td>" + announceRs.getLong("id") + "</td>");
                out.println("<td>" + announceRs.getLong("course_id") + "</td>");
                out.println("<td>" + (announceRs.getString("course_name") != null ? announceRs.getString("course_name") : "N/A") + "</td>");
                
                // Handle teacher_id safely - it might contain string data
                String teacherId = "N/A";
                try {
                    teacherId = String.valueOf(announceRs.getLong("teacher_id"));
                } catch (Exception e) {
                    teacherId = announceRs.getString("teacher_id") != null ? announceRs.getString("teacher_id") : "N/A";
                }
                out.println("<td>" + teacherId + "</td>");
                
                out.println("<td>" + (announceRs.getString("title") != null ? announceRs.getString("title") : "N/A") + "</td>");
                out.println("<td>" + (announceRs.getString("content") != null ? announceRs.getString("content") : "N/A") + "</td>");
                out.println("<td>" + (announceRs.getTimestamp("created_at") != null ? announceRs.getTimestamp("created_at").toString() : "N/A") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
            // Show assignments
            out.println("<h2>Assignments:</h2>");
            out.println("<table border='1'>");
            out.println("<tr><th>ID</th><th>Course ID</th><th>Course Name</th><th>Teacher ID</th><th>Title</th><th>Description</th><th>Due Date</th><th>Max Points</th><th>Created Date</th></tr>");
            
            String assignmentsQuery = "SELECT a.*, c.course_name FROM assignments a LEFT JOIN courses c ON a.course_id = c.id ORDER BY a.created_date DESC LIMIT 10";
            PreparedStatement assignStmt = conn.prepareStatement(assignmentsQuery);
            ResultSet assignRs = assignStmt.executeQuery();
            
            while (assignRs.next()) {
                out.println("<tr>");
                out.println("<td>" + assignRs.getLong("id") + "</td>");
                out.println("<td>" + assignRs.getString("course_id") + "</td>");
                out.println("<td>" + (assignRs.getString("course_name") != null ? assignRs.getString("course_name") : "N/A") + "</td>");
                
                // Handle teacher_id safely
                String teacherId = "N/A";
                try {
                    teacherId = String.valueOf(assignRs.getLong("teacher_id"));
                } catch (Exception e) {
                    teacherId = assignRs.getString("teacher_id") != null ? assignRs.getString("teacher_id") : "N/A";
                }
                out.println("<td>" + teacherId + "</td>");
                
                out.println("<td>" + (assignRs.getString("title") != null ? assignRs.getString("title") : "N/A") + "</td>");
                String description = assignRs.getString("description");
                if (description != null) {
                    if (description.length() > 50) {
                        description = description.substring(0, 50) + "...";
                    }
                    out.println("<td>" + description + "</td>");
                } else {
                    out.println("<td>N/A</td>");
                }
                out.println("<td>" + (assignRs.getTimestamp("due_date") != null ? assignRs.getTimestamp("due_date").toString() : "N/A") + "</td>");
                out.println("<td>" + assignRs.getInt("max_points") + "</td>");
                out.println("<td>" + (assignRs.getTimestamp("created_date") != null ? assignRs.getTimestamp("created_date").toString() : "N/A") + "</td>");
                out.println("</tr>");
            }
            out.println("</table>");
            
        } catch (SQLException e) {
            out.println("<p>Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
        
        out.println("</body></html>");
    }
}
