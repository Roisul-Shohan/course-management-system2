package com.coursemanagement.dao;

import com.coursemanagement.model.Course;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import java.io.*;
import java.util.*;
import java.util.stream.Collectors;

public class CourseDAO {
    private static final String COURSES_FILE = "courses.json";
    private ObjectMapper objectMapper;
    private List<Course> courses;

    public CourseDAO() {
        this.objectMapper = new ObjectMapper();
        this.objectMapper.registerModule(new JavaTimeModule());
        this.courses = loadCourses();
    }

    private List<Course> loadCourses() {
        try {
            File file = new File(COURSES_FILE);
            if (file.exists()) {
                return objectMapper.readValue(file, new TypeReference<List<Course>>() {});
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }

    private void saveCourses() {
        try {
            objectMapper.writeValue(new File(COURSES_FILE), courses);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public Course save(Course course) {
        if (course.getId() == null) {
            course.setId(System.currentTimeMillis());
            courses.add(course);
        } else {
            courses = courses.stream()
                    .map(c -> c.getId().equals(course.getId()) ? course : c)
                    .collect(Collectors.toList());
        }
        saveCourses();
        return course;
    }

    public Course findById(Long id) {
        return courses.stream()
                .filter(course -> course.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    public Course findByCourseCode(String courseCode) {
        return courses.stream()
                .filter(course -> course.getCourseCode().equals(courseCode))
                .findFirst()
                .orElse(null);
    }

    public List<Course> findByTeacherId(String teacherId) {
        return courses.stream()
                .filter(course -> teacherId.equals(course.getTeacherId()))
                .collect(Collectors.toList());
    }

    public List<Course> findByStudentId(String studentId) {
        return courses.stream()
                .filter(course -> course.getEnrolledStudents().contains(studentId))
                .collect(Collectors.toList());
    }

    public List<Course> findAll() {
        return new ArrayList<>(courses);
    }

    public boolean delete(Long id) {
        boolean removed = courses.removeIf(course -> course.getId().equals(id));
        if (removed) {
            saveCourses();
        }
        return removed;
    }
}
