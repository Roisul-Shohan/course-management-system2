package com.coursemanagement.model;

import java.time.LocalDateTime;
import java.util.List;
import java.util.ArrayList;

public class Course {
    private Long id;
    private String courseCode;
    private String courseName;
    private String description;
    private String teacherId;
    private String teacherName;
    private String department;
    private int credits;
    private int maxStudents;
    private List<String> enrolledStudents;
    private LocalDateTime createdDate;
    private String status; // active, inactive

    // Constructors
    public Course() {
        this.enrolledStudents = new ArrayList<>();
    }

    public Course(String courseCode, String courseName, String description, 
                  String department, int credits, int maxStudents) {
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.description = description;
        this.department = department;
        this.credits = credits;
        this.maxStudents = maxStudents;
        this.enrolledStudents = new ArrayList<>();
        this.createdDate = LocalDateTime.now();
        this.status = "active";
    }
    
    // Constructor for database usage
    public Course(String courseCode, String courseName, String description, int credits) {
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.description = description;
        this.credits = credits;
        this.maxStudents = 50; // default
        this.enrolledStudents = new ArrayList<>();
        this.createdDate = LocalDateTime.now();
        this.status = "active";
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getTeacherId() { return teacherId; }
    public void setTeacherId(String teacherId) { this.teacherId = teacherId; }

    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public int getCredits() { return credits; }
    public void setCredits(int credits) { this.credits = credits; }

    public int getMaxStudents() { return maxStudents; }
    public void setMaxStudents(int maxStudents) { this.maxStudents = maxStudents; }

    public List<String> getEnrolledStudents() { return enrolledStudents; }
    public void setEnrolledStudents(List<String> enrolledStudents) { this.enrolledStudents = enrolledStudents; }

    public LocalDateTime getCreatedDate() { return createdDate; }
    public void setCreatedDate(LocalDateTime createdDate) { this.createdDate = createdDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
