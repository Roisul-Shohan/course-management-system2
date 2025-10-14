package com.coursemanagement.servlet;

import com.coursemanagement.dao.CourseDAO;
import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.model.Course;
import com.coursemanagement.model.User;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/api/courses/*")
public class CourseServlet extends HttpServlet {
    private CourseDAO courseDAO;
    private UserDAOMySQL userDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        courseDAO = new CourseDAO();
        userDAO = new UserDAOMySQL();
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        
        try {
            if ("/all".equals(pathInfo)) {
                List<Course> courses = courseDAO.findAll();
                response.getWriter().write(objectMapper.writeValueAsString(courses));
            } else if ("/teacher".equals(pathInfo)) {
                String teacherId = request.getParameter("teacherId");
                List<Course> courses = courseDAO.findByTeacherId(teacherId);
                response.getWriter().write(objectMapper.writeValueAsString(courses));
            } else if ("/student".equals(pathInfo)) {
                String studentId = request.getParameter("studentId");
                List<Course> courses = courseDAO.findByStudentId(studentId);
                response.getWriter().write(objectMapper.writeValueAsString(courses));
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        Map<String, Object> responseMap = new HashMap<>();
        
        try {
            if ("/create".equals(pathInfo)) {
                String courseCode = request.getParameter("courseCode");
                String courseName = request.getParameter("courseName");
                String description = request.getParameter("description");
                String department = request.getParameter("department");
                int credits = Integer.parseInt(request.getParameter("credits"));
                int maxStudents = Integer.parseInt(request.getParameter("maxStudents"));
                String teacherId = request.getParameter("teacherId");
                String adminName = request.getParameter("adminName");
                
                System.out.println("🔍 DEBUG: Checking for duplicate course code: " + courseCode);
                
                // Check if course code already exists
                Course existingCourse = courseDAO.findByCourseCode(courseCode);
                if (existingCourse != null) {
                    System.err.println("❌ DEBUG: Course code " + courseCode + " already exists!");
                    responseMap.put("success", false);
                    responseMap.put("message", "Course code '" + courseCode + "' already exists. Please choose a different course code.");
                    responseMap.put("error_type", "DUPLICATE_COURSE_CODE");
                    response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                    return; // Exit early, don't create course or send emails
                }
                
                System.out.println("✅ DEBUG: Course code is unique, proceeding with creation...");
                Course course = new Course(courseCode, courseName, description, department, credits, maxStudents);
                
                // Set teacher if provided
                if (teacherId != null && !teacherId.isEmpty()) {
                    System.out.println("📊 DEBUG: Teacher ID provided: " + teacherId);
                    User teacher = userDAO.findById(Long.parseLong(teacherId));
                    if (teacher != null && "teacher".equalsIgnoreCase(teacher.getRole())) {
                        System.out.println("✅ DEBUG: Valid teacher found: " + teacher.getFullName());
                        course.setTeacherId(teacherId);
                        course.setTeacherName(teacher.getFullName());
                        
                        // Send teacher assignment email notification
                        try {
                            System.out.println("📧 DEBUG: Sending teacher assignment email to: " + teacher.getEmail());
                            sendTeacherAssignmentEmail(teacher, course, adminName);
                            System.out.println("✅ DEBUG: Teacher assignment email sent successfully");
                        } catch (Exception emailError) {
                            System.err.println("❌ DEBUG: Failed to send teacher assignment email: " + emailError.getMessage());
                            emailError.printStackTrace();
                        }
                    } else {
                        System.err.println("❌ DEBUG: Teacher not found or invalid role for ID: " + teacherId);
                    }
                } else {
                    System.out.println("📊 DEBUG: No teacher ID provided, course will be created without assigned teacher");
                }
                
                System.out.println("✅ DEBUG: Saving course to database...");
                courseDAO.save(course);
                System.out.println("✅ DEBUG: Course saved successfully with ID: " + course.getId());
                
                // Send new course notification to all approved students
                try {
                    System.out.println("📧 DEBUG: Sending new course notifications to all students...");
                    sendNewCourseNotificationToStudents(course, adminName);
                    System.out.println("✅ DEBUG: New course notifications sent successfully");
                } catch (Exception emailError) {
                    System.err.println("❌ DEBUG: Failed to send new course notifications: " + emailError.getMessage());
                    emailError.printStackTrace();
                }
                
                responseMap.put("success", true);
                responseMap.put("message", "Course created successfully");
                responseMap.put("courseId", course.getId());
                
            } else if ("/enroll".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String studentId = request.getParameter("studentId");
                
                System.out.println("🔍 DEBUG: Enrollment request - Course ID: " + courseId + ", Student ID: " + studentId);
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                User student = userDAO.findById(Long.parseLong(studentId));
                
                System.out.println("🔍 DEBUG: Course found: " + (course != null ? course.getCourseCode() : "null"));
                System.out.println("🔍 DEBUG: Student found: " + (student != null ? student.getFullName() + " (" + student.getRole() + ", " + student.getStatus() + ")" : "null"));
                
                if (course != null && student != null && "student".equalsIgnoreCase(student.getRole()) && "approved".equals(student.getStatus())) {
                    // Check if course is full
                    int currentEnrollments = courseDAO.getEnrolledStudentCount(course.getId());
                    System.out.println("🔍 DEBUG: Current enrollments: " + currentEnrollments + ", Max students: " + course.getMaxStudents());
                    
                    if (currentEnrollments < course.getMaxStudents()) {
                        // Check if already enrolled
                        boolean alreadyEnrolled = courseDAO.isStudentEnrolled(course.getId(), student.getId());
                        System.out.println("🔍 DEBUG: Already enrolled: " + alreadyEnrolled);
                        
                        if (!alreadyEnrolled) {
                            // Enroll student in database
                            boolean enrolled = courseDAO.enrollStudent(course.getId(), student.getId());
                            System.out.println("🔍 DEBUG: Enrollment result: " + enrolled);
                            
                            if (enrolled) {
                                responseMap.put("success", true);
                                responseMap.put("message", "Successfully enrolled in course " + course.getCourseCode());
                                System.out.println("✅ DEBUG: Student " + student.getFullName() + " enrolled successfully in " + course.getCourseCode());
                            } else {
                                responseMap.put("success", false);
                                responseMap.put("message", "Failed to enroll in course");
                                System.err.println("❌ DEBUG: Failed to enroll student in database");
                            }
                        } else {
                            responseMap.put("success", false);
                            responseMap.put("message", "Already enrolled in this course");
                            System.out.println("⚠️ DEBUG: Student already enrolled");
                        }
                    } else {
                        responseMap.put("success", false);
                        responseMap.put("message", "Course is full (" + currentEnrollments + "/" + course.getMaxStudents() + ")");
                        System.out.println("⚠️ DEBUG: Course is full");
                    }
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "Course or student not found, or student not approved");
                    System.err.println("❌ DEBUG: Invalid enrollment request - course/student validation failed");
                }
            } else if ("/update".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                String courseCode = request.getParameter("courseCode");
                String courseName = request.getParameter("courseName");
                String description = request.getParameter("description");
                String department = request.getParameter("department");
                String credits = request.getParameter("credits");
                String maxStudents = request.getParameter("maxStudents");
                String teacherId = request.getParameter("teacherId");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                if (course != null) {
                    // Store previous teacher info for email notifications
                    String previousTeacherId = course.getTeacherId();
                    String previousTeacherName = course.getTeacherName();
                    User previousTeacher = null;
                    if (previousTeacherId != null && !previousTeacherId.isEmpty()) {
                        previousTeacher = userDAO.findById(Long.parseLong(previousTeacherId));
                    }
                    
                    course.setCourseCode(courseCode);
                    course.setCourseName(courseName);
                    if (description != null) course.setDescription(description);
                    if (department != null) course.setDepartment(department);
                    if (credits != null) course.setCredits(Integer.parseInt(credits));
                    if (maxStudents != null) course.setMaxStudents(Integer.parseInt(maxStudents));
                    
                    // Update teacher if provided
                    if (teacherId != null && !teacherId.isEmpty()) {
                        User newTeacher = userDAO.findById(Long.parseLong(teacherId));
                        if (newTeacher != null && "teacher".equalsIgnoreCase(newTeacher.getRole())) {
                            // Check if teacher is changing
                            boolean teacherChanged = previousTeacherId == null || !previousTeacherId.equals(teacherId);
                            
                            course.setTeacherId(teacherId);
                            course.setTeacherName(newTeacher.getFullName());
                            
                            if (teacherChanged) {
                                // Send email notifications for teacher change
                                try {
                                    // Send removal email to previous teacher if exists
                                    if (previousTeacher != null) {
                                        sendTeacherRemovalEmail(previousTeacher, course, "admin", newTeacher.getFullName());
                                    }
                                    
                                    // Send assignment email to new teacher
                                    sendTeacherAssignmentEmail(newTeacher, course, "admin");
                                } catch (Exception emailError) {
                                    System.err.println("Failed to send teacher notification emails: " + emailError.getMessage());
                                    emailError.printStackTrace();
                                }
                            }
                        }
                    }
                    
                    courseDAO.save(course);
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "Course updated successfully");
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "Course not found");
                }
            } else if ("/delete".equals(pathInfo)) {
                String courseId = request.getParameter("courseId");
                
                Course course = courseDAO.findById(Long.parseLong(courseId));
                if (course != null) {
                    courseDAO.delete(Long.parseLong(courseId));
                    
                    responseMap.put("success", true);
                    responseMap.put("message", "Course deleted successfully");
                } else {
                    responseMap.put("success", false);
                    responseMap.put("message", "Course not found");
                }
            }
            
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
            
        } catch (Exception e) {
            e.printStackTrace();
            responseMap.put("success", false);
            responseMap.put("message", "Error: " + e.getMessage());
            responseMap.put("error_type", e.getClass().getSimpleName());
            responseMap.put("stack_trace", e.toString());
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
        }
    }
    
    // Email notification methods
    private void sendTeacherAssignmentEmail(User teacher, Course course, String adminName) {
        try {
            // Create URL for Node.js email service
            java.net.URL url = new java.net.URL("http://localhost:3001/send-teacher-assignment");
            java.net.HttpURLConnection conn = (java.net.HttpURLConnection) url.openConnection();
            
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);
            
            // Create JSON payload
            String jsonPayload = String.format(
                "{\"email\":\"%s\",\"teacherName\":\"%s\",\"courseCode\":\"%s\",\"courseName\":\"%s\",\"assignedDate\":\"%s\",\"adminName\":\"%s\"}",
                teacher.getEmail(),
                teacher.getFullName(),
                course.getCourseCode(),
                course.getCourseName(),
                java.time.LocalDate.now().toString(),
                adminName != null ? adminName : "Academic Administration"
            );
            
            // Send request
            try (java.io.OutputStream os = conn.getOutputStream()) {
                os.write(jsonPayload.getBytes("UTF-8"));
            }
            
            // Check response
            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                System.out.println("✅ Teacher assignment email sent to " + teacher.getEmail() + " for course " + course.getCourseCode());
            } else {
                System.err.println("❌ Failed to send teacher assignment email. Response code: " + responseCode);
            }
        } catch (Exception e) {
            System.err.println("❌ Error sending teacher assignment email: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private void sendTeacherRemovalEmail(User teacher, Course course, String adminName, String newTeacherName) {
        try {
            // Create URL for Node.js email service
            java.net.URL url = new java.net.URL("http://localhost:3001/send-teacher-removal");
            java.net.HttpURLConnection conn = (java.net.HttpURLConnection) url.openConnection();
            
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);
            
            // Create JSON payload
            String jsonPayload = String.format(
                "{\"email\":\"%s\",\"teacherName\":\"%s\",\"courseCode\":\"%s\",\"courseName\":\"%s\",\"removalDate\":\"%s\",\"adminName\":\"%s\",\"newTeacherName\":\"%s\"}",
                teacher.getEmail(),
                teacher.getFullName(),
                course.getCourseCode(),
                course.getCourseName(),
                java.time.LocalDate.now().toString(),
                adminName != null ? adminName : "Academic Administration",
                newTeacherName != null ? newTeacherName : ""
            );
            
            // Send request
            try (java.io.OutputStream os = conn.getOutputStream()) {
                os.write(jsonPayload.getBytes("UTF-8"));
            }
            
            // Check response
            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                System.out.println("✅ Teacher removal email sent to " + teacher.getEmail() + " for course " + course.getCourseCode());
            } else {
                System.err.println("❌ Failed to send teacher removal email. Response code: " + responseCode);
            }
        } catch (Exception e) {
            System.err.println("❌ Error sending teacher removal email: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private void sendNewCourseNotificationToStudents(Course course, String adminName) {
        try {
            // Get all approved students
            List<User> allStudents = userDAO.findByRole("student");
            List<String> studentEmails = allStudents.stream()
                .filter(user -> "approved".equals(user.getStatus()))
                .map(User::getEmail)
                .collect(Collectors.toList());
            
            System.out.println("📧 DEBUG: Found " + studentEmails.size() + " approved students to notify");
            for (String email : studentEmails) {
                System.out.println("📧 DEBUG: - Student email: " + email);
            }
            
            if (studentEmails.isEmpty()) {
                System.out.println("⚠️ DEBUG: No approved students found, skipping email notifications");
                return;
            }
            
            // Create URL for Node.js email service
            java.net.URL url = new java.net.URL("http://localhost:3001/send-new-course-notification");
            java.net.HttpURLConnection conn = (java.net.HttpURLConnection) url.openConnection();
            
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);
            
            // Create JSON payload
            StringBuilder emailsJson = new StringBuilder();
            emailsJson.append("[");
            for (int i = 0; i < studentEmails.size(); i++) {
                if (i > 0) emailsJson.append(",");
                emailsJson.append("\"").append(studentEmails.get(i)).append("\"");
            }
            emailsJson.append("]");
            
            String jsonPayload = String.format(
                "{\"studentEmails\":%s,\"courseCode\":\"%s\",\"courseName\":\"%s\",\"teacherName\":\"%s\",\"credits\":\"%s\",\"department\":\"%s\",\"adminName\":\"%s\"}",
                emailsJson.toString(),
                course.getCourseCode(),
                course.getCourseName(),
                course.getTeacherName() != null ? course.getTeacherName() : "TBA",
                course.getCredits(),
                course.getDepartment() != null ? course.getDepartment() : "General",
                adminName != null ? adminName : "Academic Administration"
            );
            
            System.out.println("📧 DEBUG: Sending JSON payload: " + jsonPayload);
            
            // Send request
            try (java.io.OutputStream os = conn.getOutputStream()) {
                os.write(jsonPayload.getBytes("UTF-8"));
            }
            
            // Check response
            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                System.out.println("✅ New course notifications sent to " + studentEmails.size() + " students for course " + course.getCourseCode());
            } else {
                System.err.println("❌ Failed to send new course notifications. Response code: " + responseCode);
            }
        } catch (Exception e) {
            System.err.println("❌ Error sending new course notifications: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
