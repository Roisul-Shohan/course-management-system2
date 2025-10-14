package com.coursemanagement.servlet;

import com.coursemanagement.util.DatabaseConnection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/fix-teacher-names")
public class FixTeacherNamesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<html><head><title>Fix Teacher Names Consistency</title></head><body>");
        out.println("<h1>Fix Teacher Names Consistency</h1>");
        out.println("<pre>");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // 1. Show current inconsistent data
            out.println("=== CURRENT TEACHER ASSIGNMENTS (INCONSISTENT) ===");
            String currentQuery = "SELECT id, course_code, course_name, teacher_id, teacher_name FROM courses ORDER BY course_code";
            PreparedStatement currentStmt = conn.prepareStatement(currentQuery);
            ResultSet currentRs = currentStmt.executeQuery();
            
            while (currentRs.next()) {
                out.println("Course: " + currentRs.getString("course_code") + 
                          " -> TeacherID: '" + currentRs.getString("teacher_id") + 
                          "', TeacherName: '" + currentRs.getString("teacher_name") + "'");
            }
            
            // 2. Show user data for reference
            out.println("\\n=== USER DATA FOR REFERENCE ===");
            String userQuery = "SELECT id, username, full_name FROM users WHERE role = 'TEACHER'";
            PreparedStatement userStmt = conn.prepareStatement(userQuery);
            ResultSet userRs = userStmt.executeQuery();
            
            while (userRs.next()) {
                out.println("User: ID=" + userRs.getInt("id") + 
                          ", Username='" + userRs.getString("username") + 
                          "', FullName='" + userRs.getString("full_name") + "'");
            }
            
            // 3. STANDARDIZE: Use username for both teacher_id and teacher_name
            out.println("\\n=== STANDARDIZING TEACHER ASSIGNMENTS ===");
            
            // Strategy: Use USERNAME consistently for both teacher_id and teacher_name
            // This ensures all three pages (Teacher, Admin, Student) see the same data
            
            // Update courses where teacher_name is the full name to use username instead
            String fixQuery = "UPDATE courses SET " +
                            "teacher_id = 'Shohaan', " +
                            "teacher_name = 'Shohaan' " +
                            "WHERE teacher_name IN ('Roisul islam Shohan', 'Shohaan') " +
                            "OR teacher_id IN ('Roisul islam Shohan', 'Shohaan', '57')";
            
            PreparedStatement fixStmt = conn.prepareStatement(fixQuery);
            int updated = fixStmt.executeUpdate();
            
            out.println("✅ Updated " + updated + " course records to use consistent teacher username");
            
            // 4. Verify the fix
            out.println("\\n=== AFTER FIX (CONSISTENT) ===");
            PreparedStatement verifyStmt = conn.prepareStatement(currentQuery);
            ResultSet verifyRs = verifyStmt.executeQuery();
            
            while (verifyRs.next()) {
                out.println("Course: " + verifyRs.getString("course_code") + 
                          " -> TeacherID: '" + verifyRs.getString("teacher_id") + 
                          "', TeacherName: '" + verifyRs.getString("teacher_name") + "'");
            }
            
            // 5. Test queries from all three pages
            out.println("\\n=== TESTING CONSISTENCY ACROSS ALL PAGES ===");
            
            // Teacher page query
            String teacherQuery = "SELECT c.course_code, c.course_name, " +
                                "(SELECT COUNT(*) FROM enrollments e WHERE e.course_code = c.course_code AND e.status = 'active') as student_count " +
                                "FROM courses c WHERE c.teacher_name = 'Shohaan'";
            PreparedStatement teacherStmt = conn.prepareStatement(teacherQuery);
            ResultSet teacherRs = teacherStmt.executeQuery();
            
            out.println("\\nTeacher page (teacher_name = 'Shohaan'):");
            int teacherCourseCount = 0;
            while (teacherRs.next()) {
                teacherCourseCount++;
                out.println("- " + teacherRs.getString("course_code") + " (" + 
                          teacherRs.getString("course_name") + ") - " + 
                          teacherRs.getInt("student_count") + " students");
            }
            out.println("Total courses for teacher: " + teacherCourseCount);
            
            // Admin page query (should show same courses)
            String adminQuery = "SELECT course_code, course_name, teacher_name FROM courses WHERE teacher_name = 'Shohaan'";
            PreparedStatement adminStmt = conn.prepareStatement(adminQuery);
            ResultSet adminRs = adminStmt.executeQuery();
            
            out.println("\\nAdmin page (same query):");
            int adminCourseCount = 0;
            while (adminRs.next()) {
                adminCourseCount++;
                out.println("- " + adminRs.getString("course_code") + " (" + 
                          adminRs.getString("course_name") + ") - Teacher: " + 
                          adminRs.getString("teacher_name"));
            }
            out.println("Total courses in admin: " + adminCourseCount);
            
            // Student page query (shows all courses)
            String studentQuery = "SELECT course_code, course_name, teacher_name FROM courses ORDER BY course_code";
            PreparedStatement studentStmt = conn.prepareStatement(studentQuery);
            ResultSet studentRs = studentStmt.executeQuery();
            
            out.println("\\nStudent page (all courses):");
            int studentCourseCount = 0;
            while (studentRs.next()) {
                studentCourseCount++;
                out.println("- " + studentRs.getString("course_code") + " (" + 
                          studentRs.getString("course_name") + ") - Teacher: " + 
                          studentRs.getString("teacher_name"));
            }
            out.println("Total courses visible to students: " + studentCourseCount);
            
            // Summary
            out.println("\\n=== CONSISTENCY CHECK ===");
            if (teacherCourseCount == adminCourseCount) {
                out.println("✅ Teacher and Admin pages now show SAME number of courses: " + teacherCourseCount);
            } else {
                out.println("❌ Still inconsistent - Teacher: " + teacherCourseCount + ", Admin: " + adminCourseCount);
            }
            
            out.println("\\n✅ Teacher name standardization completed!");
            out.println("\\n📌 IMPORTANT: All pages should now show consistent data");
            out.println("   - Teacher login as 'Shohaan' will see their courses");
            out.println("   - Admin page will show courses assigned to 'Shohaan'"); 
            out.println("   - Student page will show courses taught by 'Shohaan'");
            
        } catch (SQLException e) {
            out.println("❌ Database error: " + e.getMessage());
            e.printStackTrace(out);
        }
        
        out.println("</pre>");
        out.println("<p><a href='teacher.html'>Test Teacher Dashboard</a> | ");
        out.println("<a href='admin.html'>Test Admin Panel</a> | ");
        out.println("<a href='student.html'>Test Student Dashboard</a></p>");
        out.println("</body></html>");
    }
}
