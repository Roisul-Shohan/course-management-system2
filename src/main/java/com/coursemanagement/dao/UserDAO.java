package com.coursemanagement.dao;

import com.coursemanagement.model.User;
import com.coursemanagement.util.DatabaseConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.*;

public class UserDAO {

    public User save(User user) {
        if (user.getId() == null) {
            return insert(user);
        } else {
            return update(user);
        }
    }
    
    private User insert(User user) {
        String sql = "INSERT INTO users (username, password, email, full_name, phone, department, role, " +
                     "status, email_verified, verification_code, verification_code_expiry, " +
                     "approved_by, approved_date, registration_date) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            statement.setString(1, user.getUsername());
            statement.setString(2, user.getPassword());
            statement.setString(3, user.getEmail());
            statement.setString(4, user.getFullName());
            statement.setString(5, user.getPhone());
            statement.setString(6, user.getDepartment());
            statement.setString(7, user.getRole());
            statement.setString(8, user.getStatus());
            statement.setBoolean(9, user.isEmailVerified());
            statement.setString(10, user.getVerificationCode());
            statement.setTimestamp(11, user.getVerificationCodeExpiry() != null ?
                Timestamp.valueOf(user.getVerificationCodeExpiry()) : null);
            statement.setString(12, user.getApprovedBy());
            statement.setTimestamp(13, user.getApprovedDate() != null ?
                Timestamp.valueOf(user.getApprovedDate()) : null);
            statement.setTimestamp(14, user.getRegistrationDate() != null ?
                Timestamp.valueOf(user.getRegistrationDate()) : Timestamp.valueOf(LocalDateTime.now()));
            
            int affectedRows = statement.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Creating user failed, no rows affected.");
            }
            
            try (ResultSet generatedKeys = statement.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    user.setId(generatedKeys.getLong(1));
                } else {
                    throw new SQLException("Creating user failed, no ID obtained.");
                }
            }
            
            return user;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error saving user", e);
        }
    }
    
    private User update(User user) {
        String sql = "UPDATE users SET username = ?, password = ?, email = ?, full_name = ?, phone = ?, " +
                     "department = ?, role = ?, status = ?, email_verified = ?, verification_code = ?, " +
                     "verification_code_expiry = ?, approved_by = ?, approved_date = ? WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, user.getUsername());
            statement.setString(2, user.getPassword());
            statement.setString(3, user.getEmail());
            statement.setString(4, user.getFullName());
            statement.setString(5, user.getPhone());
            statement.setString(6, user.getDepartment());
            statement.setString(7, user.getRole());
            statement.setString(8, user.getStatus());
            statement.setBoolean(9, user.isEmailVerified());
            statement.setString(10, user.getVerificationCode());
            statement.setTimestamp(11, user.getVerificationCodeExpiry() != null ?
                Timestamp.valueOf(user.getVerificationCodeExpiry()) : null);
            statement.setString(12, user.getApprovedBy());
            statement.setTimestamp(13, user.getApprovedDate() != null ?
                Timestamp.valueOf(user.getApprovedDate()) : null);
            statement.setLong(14, user.getId());
            
            statement.executeUpdate();
            return user;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error updating user", e);
        }
    }

    public User findById(Long id) {
        String sql = "SELECT * FROM users WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, id);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToUser(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, username);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToUser(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, email);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToUser(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public boolean emailExists(String email) {
        return findByEmail(email) != null;
    }

    public User findByVerificationCode(String verificationCode) {
        String sql = "SELECT * FROM users WHERE verification_code = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, verificationCode);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return mapResultSetToUser(resultSet);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<User> findByStatus(String status) {
        String sql = "SELECT * FROM users WHERE status = ?";
        List<User> users = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, status);
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                users.add(mapResultSetToUser(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public List<User> findByRole(String role) {
        String sql = "SELECT * FROM users WHERE role = ?";
        List<User> users = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, role);
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                users.add(mapResultSetToUser(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }
    
    public List<User> findByRoleAndStatus(String role, String status) {
        String sql = "SELECT * FROM users WHERE role = ? AND status = ?";
        List<User> users = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setString(1, role);
            statement.setString(2, status);
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                users.add(mapResultSetToUser(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public List<User> findAll() {
        String sql = "SELECT * FROM users ORDER BY registration_date DESC";
        List<User> users = new ArrayList<>();
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            ResultSet resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                users.add(mapResultSetToUser(resultSet));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public boolean delete(Long id) {
        String sql = "DELETE FROM users WHERE id = ?";
        
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            
            statement.setLong(1, id);
            return statement.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    private User mapResultSetToUser(ResultSet resultSet) throws SQLException {
        User user = new User();
        user.setId(resultSet.getLong("id"));
        user.setUsername(resultSet.getString("username"));
        user.setPassword(resultSet.getString("password"));
        user.setEmail(resultSet.getString("email"));
        user.setFullName(resultSet.getString("full_name"));
        user.setPhone(resultSet.getString("phone"));
        user.setDepartment(resultSet.getString("department"));
        user.setRole(resultSet.getString("role"));
        user.setStatus(resultSet.getString("status"));
        user.setEmailVerified(resultSet.getBoolean("email_verified"));
        user.setVerificationCode(resultSet.getString("verification_code"));
        
        Timestamp verificationExpiry = resultSet.getTimestamp("verification_code_expiry");
        if (verificationExpiry != null) {
            user.setVerificationCodeExpiry(verificationExpiry.toLocalDateTime());
        }
        
        user.setApprovedBy(resultSet.getString("approved_by"));
        
        Timestamp approvedDate = resultSet.getTimestamp("approved_date");
        if (approvedDate != null) {
            user.setApprovedDate(approvedDate.toLocalDateTime());
        }
        
        Timestamp registrationDate = resultSet.getTimestamp("registration_date");
        if (registrationDate != null) {
            user.setRegistrationDate(registrationDate.toLocalDateTime());
        }
        
        return user;
    }
}
