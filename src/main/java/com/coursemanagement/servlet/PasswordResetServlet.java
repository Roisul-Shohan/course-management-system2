package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.model.User;
import com.coursemanagement.service.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/password-reset/*")
public class PasswordResetServlet extends HttpServlet {
    private UserDAOMySQL userDAO;
    private EmailService emailService;
    private ObjectMapper objectMapper;
    
    @Override
    public void init() throws ServletException {
        userDAO = new UserDAOMySQL();
        emailService = new EmailService();
        objectMapper = new ObjectMapper();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String pathInfo = request.getPathInfo();
        Map<String, Object> responseMap = new HashMap<>();
        
        try {
            if ("/request".equals(pathInfo)) {
                handlePasswordResetRequest(request, responseMap);
            } else if ("/verify".equals(pathInfo)) {
                handlePasswordResetVerification(request, responseMap);
            } else if ("/reset".equals(pathInfo)) {
                handlePasswordReset(request, responseMap);
            } else {
                responseMap.put("success", false);
                responseMap.put("message", "Invalid endpoint");
            }
            
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
            
        } catch (Exception e) {
            e.printStackTrace();
            responseMap.put("success", false);
            responseMap.put("message", "Internal server error: " + e.getMessage());
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
        }
    }
    
    private void handlePasswordResetRequest(HttpServletRequest request, Map<String, Object> responseMap) {
        String email = request.getParameter("email");
        
        if (email == null || email.trim().isEmpty()) {
            responseMap.put("success", false);
            responseMap.put("message", "Email is required");
            return;
        }
        
        User user = userDAO.findByEmail(email.trim());
        if (user == null) {
            responseMap.put("success", false);
            responseMap.put("message", "No account found with this email address");
            return;
        }
        
        // Check if user is approved and email verified
        if (!"approved".equals(user.getStatus())) {
            responseMap.put("success", false);
            responseMap.put("message", "Account is not approved yet. Please contact administrator.");
            return;
        }
        
        if (!user.isEmailVerified()) {
            responseMap.put("success", false);
            responseMap.put("message", "Email is not verified. Please verify your email first.");
            return;
        }
        
        // Generate reset token (6 digits for simplicity, like email verification)
        String resetToken = generateResetToken();
        LocalDateTime expiry = LocalDateTime.now().plusMinutes(15); // 15 minutes validity
        
        user.setPasswordResetToken(resetToken);
        user.setPasswordResetExpiry(expiry);
        userDAO.save(user);
        
        // Send reset email
        boolean emailSent = emailService.sendPasswordResetEmail(
            user.getEmail(),
            user.getFullName(),
            resetToken
        );
        
        if (emailSent) {
            responseMap.put("success", true);
            responseMap.put("message", "Password reset code sent to your email. The code will expire in 15 minutes.");
        } else {
            responseMap.put("success", false);
            responseMap.put("message", "Failed to send reset email. Please try again.");
        }
    }
    
    private void handlePasswordResetVerification(HttpServletRequest request, Map<String, Object> responseMap) {
        String email = request.getParameter("email");
        String token = request.getParameter("token");
        
        if (email == null || token == null || email.trim().isEmpty() || token.trim().isEmpty()) {
            responseMap.put("success", false);
            responseMap.put("message", "Email and reset code are required");
            return;
        }
        
        User user = userDAO.findByEmail(email.trim());
        if (user == null) {
            responseMap.put("success", false);
            responseMap.put("message", "Invalid email or reset code");
            return;
        }
        
        if (token.trim().equals(user.getPasswordResetToken()) && 
            user.getPasswordResetExpiry() != null && 
            user.getPasswordResetExpiry().isAfter(LocalDateTime.now())) {
            
            responseMap.put("success", true);
            responseMap.put("message", "Reset code verified successfully. You can now set a new password.");
        } else {
            responseMap.put("success", false);
            responseMap.put("message", "Invalid or expired reset code");
        }
    }
    
    private void handlePasswordReset(HttpServletRequest request, Map<String, Object> responseMap) {
        String email = request.getParameter("email");
        String token = request.getParameter("token");
        String newPassword = request.getParameter("newPassword");
        
        if (email == null || token == null || newPassword == null || 
            email.trim().isEmpty() || token.trim().isEmpty() || newPassword.trim().isEmpty()) {
            responseMap.put("success", false);
            responseMap.put("message", "Email, reset code, and new password are required");
            return;
        }
        
        if (newPassword.trim().length() < 6) {
            responseMap.put("success", false);
            responseMap.put("message", "Password must be at least 6 characters long");
            return;
        }
        
        User user = userDAO.findByEmail(email.trim());
        if (user == null) {
            responseMap.put("success", false);
            responseMap.put("message", "Invalid email or reset code");
            return;
        }
        
        if (!token.trim().equals(user.getPasswordResetToken()) || 
            user.getPasswordResetExpiry() == null || 
            user.getPasswordResetExpiry().isBefore(LocalDateTime.now())) {
            
            responseMap.put("success", false);
            responseMap.put("message", "Invalid or expired reset code");
            return;
        }
        
        // Update password and clear reset token
        String hashedPassword = BCrypt.hashpw(newPassword.trim(), BCrypt.gensalt());
        user.setPassword(hashedPassword);
        user.setPasswordResetToken(null);
        user.setPasswordResetExpiry(null);
        userDAO.save(user);
        
        responseMap.put("success", true);
        responseMap.put("message", "Password reset successfully. You can now login with your new password.");
    }
    
    private String generateResetToken() {
        SecureRandom random = new SecureRandom();
        int token = 100000 + random.nextInt(900000); // 6-digit number
        return String.valueOf(token);
    }
}
