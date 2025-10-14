package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.model.User;
import com.coursemanagement.service.EmailNotificationService;
import com.fasterxml.jackson.databind.ObjectMapper;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/resend-verification")
public class ResendVerificationServlet extends HttpServlet {
    private UserDAOMySQL userDAO;
    private EmailNotificationService emailService;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAOMySQL();
        emailService = new EmailNotificationService();
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String userId = request.getParameter("userId");
            Map<String, Object> responseMap = new HashMap<>();

            if (userId == null || userId.isEmpty()) {
                responseMap.put("success", false);
                responseMap.put("message", "User ID is required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Find user by ID
            User user = userDAO.findById(Long.parseLong(userId));
            
            if (user == null) {
                responseMap.put("success", false);
                responseMap.put("message", "User not found");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check if user is already verified
            if (user.isEmailVerified()) {
                responseMap.put("success", false);
                responseMap.put("message", "Email is already verified");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Generate new verification code
            String newVerificationCode = String.format("%06d", (int)(Math.random() * 1000000));
            user.setVerificationCode(newVerificationCode);
            user.setVerificationCodeExpiry(LocalDateTime.now().plusMinutes(15));
            
            // Update user with new verification code
            userDAO.save(user);

            // Send new verification email
            boolean emailSent = emailService.sendVerificationEmail(
                user.getEmail(), 
                user.getFullName(), 
                newVerificationCode
            );

            if (emailSent) {
                responseMap.put("success", true);
                responseMap.put("message", "New verification code sent to your email");
            } else {
                responseMap.put("success", false);
                responseMap.put("message", "Failed to send verification email. Please try again later.");
            }

            response.getWriter().write(objectMapper.writeValueAsString(responseMap));

        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "Internal server error");
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }
}
