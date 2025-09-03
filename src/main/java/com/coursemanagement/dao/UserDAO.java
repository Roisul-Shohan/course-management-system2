package com.coursemanagement.dao;

import com.coursemanagement.model.User;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import java.io.*;
import java.util.*;
import java.util.stream.Collectors;

public class UserDAO {
    private static final String USERS_FILE = "users.json";
    private ObjectMapper objectMapper;
    private List<User> users;

    public UserDAO() {
        this.objectMapper = new ObjectMapper();
        this.objectMapper.registerModule(new JavaTimeModule());
        this.users = loadUsers();
    }

    private List<User> loadUsers() {
        try {
            File file = new File(USERS_FILE);
            if (file.exists()) {
                return objectMapper.readValue(file, new TypeReference<List<User>>() {});
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return new ArrayList<>();
    }

    private void saveUsers() {
        try {
            objectMapper.writeValue(new File(USERS_FILE), users);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    public User save(User user) {
        if (user.getId() == null) {
            user.setId(System.currentTimeMillis());
            users.add(user);
        } else {
            users = users.stream()
                    .map(u -> u.getId().equals(user.getId()) ? user : u)
                    .collect(Collectors.toList());
        }
        saveUsers();
        return user;
    }

    public User findById(Long id) {
        return users.stream()
                .filter(user -> user.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    public User findByUsername(String username) {
        return users.stream()
                .filter(user -> user.getUsername().equals(username))
                .findFirst()
                .orElse(null);
    }

    public User findByEmail(String email) {
        return users.stream()
                .filter(user -> user.getEmail().equals(email))
                .findFirst()
                .orElse(null);
    }

    public User findByVerificationCode(String verificationCode) {
        return users.stream()
                .filter(user -> verificationCode.equals(user.getVerificationCode()))
                .findFirst()
                .orElse(null);
    }

    public List<User> findByStatus(String status) {
        return users.stream()
                .filter(user -> status.equals(user.getStatus()))
                .collect(Collectors.toList());
    }

    public List<User> findByRole(String role) {
        return users.stream()
                .filter(user -> role.equals(user.getRole()))
                .collect(Collectors.toList());
    }

    public List<User> findAll() {
        return new ArrayList<>(users);
    }

    public boolean delete(Long id) {
        boolean removed = users.removeIf(user -> user.getId().equals(id));
        if (removed) {
            saveUsers();
        }
        return removed;
    }
}
