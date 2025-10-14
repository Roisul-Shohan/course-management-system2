package com.coursemanagement.model;

import java.time.LocalDateTime;

public class Announcement {
    private Long id;
    private String courseId;
    private String courseName;
    private String teacherId;
    private String teacherName;
    private String title;
    private String content;
    private String priority; // high, medium, low
    private boolean urgent; // true for urgent announcements
    private LocalDateTime createdDate;
    private boolean emailSent;

    // Constructors
    public Announcement() {}

    public Announcement(String courseId, String courseName, String teacherId, 
                       String teacherName, String title, String content, String priority) {
        this.courseId = courseId;
        this.courseName = courseName;
        this.teacherId = teacherId;
        this.teacherName = teacherName;
        this.title = title;
        this.content = content;
        this.priority = priority;
        this.urgent = "high".equalsIgnoreCase(priority);
        this.createdDate = LocalDateTime.now();
        this.emailSent = false;
    }

    // Getters and Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCourseId() { return courseId; }
    public void setCourseId(String courseId) { this.courseId = courseId; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public String getTeacherId() { return teacherId; }
    public void setTeacherId(String teacherId) { this.teacherId = teacherId; }

    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }

    public LocalDateTime getCreatedDate() { return createdDate; }
    public void setCreatedDate(LocalDateTime createdDate) { this.createdDate = createdDate; }

    public boolean isUrgent() { return urgent; }
    public void setUrgent(boolean urgent) { this.urgent = urgent; }

    public boolean isEmailSent() { return emailSent; }
    public void setEmailSent(boolean emailSent) { this.emailSent = emailSent; }
}
