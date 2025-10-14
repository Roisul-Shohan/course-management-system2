package com.coursemanagement.servlet;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/system/settings")
public class SystemSettingsServlet extends HttpServlet {
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
        
        // Initialize settings table if not exists
        initializeSettingsTable();
    }
    
    private void initializeSettingsTable() {
        try (Connection conn = getConnection()) {
            // Create settings table if it doesn't exist
            String createTable = "CREATE TABLE IF NOT EXISTS system_settings (" +
                    "setting_key VARCHAR(50) PRIMARY KEY," +
                    "setting_value TEXT," +
                    "description VARCHAR(255)," +
                    "last_updated DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP," +
                    "updated_by VARCHAR(50)" +
                    ")";
            
            try (PreparedStatement stmt = conn.prepareStatement(createTable)) {
                stmt.executeUpdate();
                System.out.println("System settings table initialized");
            }
            
            // Insert default settings if they don't exist
            initializeDefaultSettings(conn);
            
        } catch (Exception e) {
            System.err.println("Error initializing settings table: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private void initializeDefaultSettings(Connection conn) throws SQLException {
        String[] defaultSettings = {
            "max_students_per_course,50,Default maximum students allowed per course",
            "registration_enabled,true,Whether new user registration is enabled",
            "auto_approve_teachers,false,Whether teacher registrations are automatically approved",
            "auto_approve_students,false,Whether student registrations are automatically approved",
            "dark_mode,false,Whether dark mode is enabled by default",
            "maintenance_mode,false,Whether system is in maintenance mode"
        };
        
        for (String setting : defaultSettings) {
            String[] parts = setting.split(",", 3);
            String key = parts[0];
            String value = parts[1];
            String description = parts[2];
            
            // Check if setting already exists
            String checkSql = "SELECT COUNT(*) FROM system_settings WHERE setting_key = ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setString(1, key);
                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (rs.next() && rs.getInt(1) == 0) {
                        // Setting doesn't exist, insert it
                        String insertSql = "INSERT INTO system_settings (setting_key, setting_value, description, updated_by) VALUES (?, ?, ?, ?)";
                        try (PreparedStatement insertStmt = conn.prepareStatement(insertSql)) {
                            insertStmt.setString(1, key);
                            insertStmt.setString(2, value);
                            insertStmt.setString(3, description);
                            insertStmt.setString(4, "system");
                            insertStmt.executeUpdate();
                        }
                    }
                }
            }
        }
        
        System.out.println("Default system settings initialized");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try (Connection conn = getConnection()) {
            Map<String, Object> settings = new HashMap<>();
            
            String sql = "SELECT setting_key, setting_value FROM system_settings";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                try (ResultSet rs = stmt.executeQuery()) {
                    while (rs.next()) {
                        String key = rs.getString("setting_key");
                        String value = rs.getString("setting_value");
                        
                        // Convert string values to appropriate types
                        Object convertedValue = convertValue(key, value);
                        settings.put(key, convertedValue);
                    }
                }
            }
            
            response.getWriter().write(objectMapper.writeValueAsString(settings));
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            Map<String, Object> error = new HashMap<>();
            error.put("error", "Failed to fetch settings: " + e.getMessage());
            response.getWriter().write(objectMapper.writeValueAsString(error));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> responseMap = new HashMap<>();
        
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false); // Use transaction
            
            // Get parameters
            String maxStudents = request.getParameter("maxStudentsPerCourse");
            String registrationEnabled = request.getParameter("registrationEnabled");
            String autoApproveTeachers = request.getParameter("autoApproveTeachers");
            String autoApproveStudents = request.getParameter("autoApproveStudents");
            String darkMode = request.getParameter("darkMode");
            String maintenanceMode = request.getParameter("maintenanceMode");
            String updatedBy = request.getParameter("updatedBy");
            
            System.out.println("Updating system settings:");
            System.out.println("Max Students: " + maxStudents);
            System.out.println("Registration Enabled: " + registrationEnabled);
            System.out.println("Auto Approve Teachers: " + autoApproveTeachers);
            System.out.println("Auto Approve Students: " + autoApproveStudents);
            System.out.println("Dark Mode: " + darkMode);
            System.out.println("Maintenance Mode: " + maintenanceMode);
            
            // Update each setting
            updateSetting(conn, "max_students_per_course", maxStudents != null && !maxStudents.isEmpty() ? maxStudents : "null", updatedBy);
            updateSetting(conn, "registration_enabled", registrationEnabled != null ? "true" : "false", updatedBy);
            updateSetting(conn, "auto_approve_teachers", autoApproveTeachers != null ? "true" : "false", updatedBy);
            updateSetting(conn, "auto_approve_students", autoApproveStudents != null ? "true" : "false", updatedBy);
            updateSetting(conn, "dark_mode", darkMode != null ? "true" : "false", updatedBy);
            updateSetting(conn, "maintenance_mode", maintenanceMode != null ? "true" : "false", updatedBy);
            
            conn.commit();
            
            responseMap.put("success", true);
            responseMap.put("message", "System settings updated successfully");
            
        } catch (Exception e) {
            e.printStackTrace();
            responseMap.put("success", false);
            responseMap.put("message", "Failed to update settings: " + e.getMessage());
        }
        
        response.getWriter().write(objectMapper.writeValueAsString(responseMap));
    }
    
    private void updateSetting(Connection conn, String key, String value, String updatedBy) throws SQLException {
        String sql = "UPDATE system_settings SET setting_value = ?, updated_by = ?, last_updated = ? WHERE setting_key = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, value);
            stmt.setString(2, updatedBy != null ? updatedBy : "admin");
            stmt.setObject(3, LocalDateTime.now());
            stmt.setString(4, key);
            int updated = stmt.executeUpdate();
            System.out.println("Updated setting " + key + " = " + value + " (rows affected: " + updated + ")");
        }
    }
    
    private Object convertValue(String key, String value) {
        if (value == null || "null".equals(value)) {
            return null;
        }
        
        // Convert based on setting type
        switch (key) {
            case "max_students_per_course":
                try {
                    return Integer.parseInt(value);
                } catch (NumberFormatException e) {
                    return null;
                }
            case "registration_enabled":
            case "auto_approve_teachers":
            case "auto_approve_students":
            case "dark_mode":
            case "maintenance_mode":
                return Boolean.parseBoolean(value);
            default:
                return value;
        }
    }
    
    private Connection getConnection() throws SQLException {
        String url = "jdbc:mysql://localhost:3306/course_management";
        String username = "root";
        String password = "ilovemysql";
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL driver not found", e);
        }
        
        return DriverManager.getConnection(url, username, password);
    }
}
