package com.coursemanagement.dao;

import com.coursemanagement.model.Announcement;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import java.io.*;
import java.util.*;
import java.util.stream.Collectors;

public class AnnouncementDAO {
    private static final String ANNOUNCEMENTS_FILE = "announcements.json";
    private ObjectMapper objectMapper;
    private List<Announcement> announcements;

    public AnnouncementDAO() {
        this.objectMapper = new ObjectMapper();
        this.objectMapper.registerModule(new JavaTimeModule());
        this.announcements = loadAnnouncements();
    }

    private List<Announcement> loadAnnouncements() {
        try {
            File file = new File(ANNOUNCEMENTS_FILE);
            if (file.exists()) {
                return objectMapper.readValue(file, new TypeReference<List<Announcement>>() {});
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }

    private void saveAnnouncements() {
        try {
            objectMapper.writeValue(new File(ANNOUNCEMENTS_FILE), announcements);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public Announcement save(Announcement announcement) {
        if (announcement.getId() == null) {
            announcement.setId(System.currentTimeMillis());
            announcements.add(announcement);
        } else {
            announcements = announcements.stream()
                    .map(a -> a.getId().equals(announcement.getId()) ? announcement : a)
                    .collect(Collectors.toList());
        }
        saveAnnouncements();
        return announcement;
    }

    public List<Announcement> findByCourseId(String courseId) {
        return announcements.stream()
                .filter(announcement -> courseId.equals(announcement.getCourseId()))
                .collect(Collectors.toList());
    }

    public List<Announcement> findByTeacherId(String teacherId) {
        return announcements.stream()
                .filter(announcement -> teacherId.equals(announcement.getTeacherId()))
                .collect(Collectors.toList());
    }

    public List<Announcement> findAll() {
        return new ArrayList<>(announcements);
    }

    public boolean delete(Long id) {
        boolean removed = announcements.removeIf(announcement -> announcement.getId().equals(id));
        if (removed) {
            saveAnnouncements();
        }
        return removed;
    }
}
