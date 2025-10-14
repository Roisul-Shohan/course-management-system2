package com.coursemanagement.dao;

import com.coursemanagement.model.User;
import com.coursemanagement.util.DatabaseConnection;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.*;

public class UserDAOMySQL {

    public User save(User user) {
        String sql;
        if (user.getId() == null) {
            sql = "INSERT INTO users (username, password, email, full_name, phone, department, role, status, email_verified, verification_code, verification_code_expiry, password_reset_token, password_reset_expiry, approved_by, approved_date, registration_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        } else {
            sql = "UPDATE users SET username=?, password=?, email=?, full_name=?, phone=?, department=?, role=?, status=?, email_verified=?, verification_code=?, verification_code_expiry=?, password_reset_token=?, password_reset_expiry=?, approved_by=?, approved_date=? WHERE id=?";
        }
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, user.getUsername());
            stmt.setString(2, user.getPassword());
            stmt.setString(3, user.getEmail());
            stmt.setString(4, user.getFullName());
            stmt.setString(5, user.getPhone());
            stmt.setString(6, user.getDepartment());
            stmt.setString(7, user.getRole());
            stmt.setString(8, user.getStatus());
            stmt.setBoolean(9, user.isEmailVerified());
            stmt.setString(10, user.getVerificationCode());
            stmt.setTimestamp(11, user.getVerificationCodeExpiry() != null ? Timestamp.valueOf(user.getVerificationCodeExpiry()) : null);
            stmt.setString(12, user.getPasswordResetToken());
            stmt.setTimestamp(13, user.getPasswordResetExpiry() != null ? Timestamp.valueOf(user.getPasswordResetExpiry()) : null);
            stmt.setString(14, user.getApprovedBy());
            stmt.setTimestamp(15, user.getApprovedDate() != null ? Timestamp.valueOf(user.getApprovedDate()) : null);
            
            if (user.getId() == null) {
                stmt.setTimestamp(16, user.getRegistrationDate() != null ? Timestamp.valueOf(user.getRegistrationDate()) : Timestamp.valueOf(LocalDateTime.now()));
            } else {
                stmt.setLong(16, user.getId());
            }
            
            stmt.executeUpdate();
            
            if (user.getId() == null) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        user.setId(rs.getLong(1));
                    }
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return user;
    }

    public User findById(Long id) {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByVerificationCode(String code) {
        String sql = "SELECT * FROM users WHERE verification_code = ? AND verification_code_expiry > NOW()";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, code);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByPasswordResetToken(String token) {
        String sql = "SELECT * FROM users WHERE password_reset_token = ? AND password_reset_expiry > NOW()";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, token);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<User> findByRole(String role) {
        String sql = "SELECT * FROM users WHERE role = ?";
        List<User> users = new ArrayList<>();
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, role);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    users.add(mapResultSetToUser(rs));
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return users;
    }

    public List<User> findByStatus(String status) {
        String sql = "SELECT * FROM users WHERE status = ?";
        List<User> users = new ArrayList<>();
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    users.add(mapResultSetToUser(rs));
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return users;
    }

    public List<User> findAll() {
        String sql = "SELECT * FROM users ORDER BY registration_date DESC";
        List<User> users = new ArrayList<>();
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                users.add(mapResultSetToUser(rs));
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return users;
    }

    public boolean delete(Long id) {
        String sql = "DELETE FROM users WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return false;
    }

    public boolean authenticate(String username, String password) {
        User user = findByUsername(username);
        if (user != null) {
            return BCrypt.checkpw(password, user.getPassword());
        }
        return false;
    }

    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getLong("id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setFullName(rs.getString("full_name"));
        user.setPhone(rs.getString("phone"));
        user.setDepartment(rs.getString("department"));
        user.setRole(rs.getString("role"));
        user.setStatus(rs.getString("status"));
        user.setEmailVerified(rs.getBoolean("email_verified"));
        user.setVerificationCode(rs.getString("verification_code"));
        
        Timestamp verificationExpiry = rs.getTimestamp("verification_code_expiry");
        if (verificationExpiry != null) {
            user.setVerificationCodeExpiry(verificationExpiry.toLocalDateTime());
        }
        
        user.setPasswordResetToken(rs.getString("password_reset_token"));
        
        Timestamp passwordResetExpiry = rs.getTimestamp("password_reset_expiry");
        if (passwordResetExpiry != null) {
            user.setPasswordResetExpiry(passwordResetExpiry.toLocalDateTime());
        }
        
        user.setApprovedBy(rs.getString("approved_by"));
        
        Timestamp approvedDate = rs.getTimestamp("approved_date");
        if (approvedDate != null) {
            user.setApprovedDate(approvedDate.toLocalDateTime());
        }
        
        Timestamp registrationDate = rs.getTimestamp("registration_date");
        if (registrationDate != null) {
            user.setRegistrationDate(registrationDate.toLocalDateTime());
        }
        
        return user;
    }
}
