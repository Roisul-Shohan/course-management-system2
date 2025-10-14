package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.model.User;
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

@WebServlet("/api/verify-email")
public class VerifyEmailServlet extends HttpServlet {
    private UserDAOMySQL userDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAOMySQL();
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String verificationCode = request.getParameter("verificationCode");
            String userId = request.getParameter("userId");

            Map<String, Object> responseMap = new HashMap<>();

            if (verificationCode == null || userId == null) {
                responseMap.put("success", false);
                responseMap.put("message", "Verification code and user ID are required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Find user by ID first, then validate verification code
            User user = userDAO.findById(Long.parseLong(userId));
            
            if (user == null) {
                responseMap.put("success", false);
                responseMap.put("message", "User not found");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }
            
            if (user.getVerificationCode() == null || !user.getVerificationCode().equals(verificationCode)) {
                responseMap.put("success", false);
                responseMap.put("message", "Invalid verification code");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check if verification code has expired
            if (user.getVerificationCodeExpiry().isBefore(LocalDateTime.now())) {
                responseMap.put("success", false);
                responseMap.put("message", "Verification code has expired");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Verify email
            user.setEmailVerified(true);
            user.setVerificationCode(null);
            user.setVerificationCodeExpiry(null);
            userDAO.save(user);

            responseMap.put("success", true);
            responseMap.put("message", "Email verified successfully! Your account is now pending admin approval.");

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
