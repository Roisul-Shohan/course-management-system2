package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAOMySQL;
import com.coursemanagement.model.User;
import com.coursemanagement.service.EmailNotificationService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/register")
public class RegisterServlet extends HttpServlet {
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
            // Parse request parameters
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String role = request.getParameter("role");
            String phone = request.getParameter("phone");
            String department = request.getParameter("department");

            Map<String, Object> responseMap = new HashMap<>();

            // Validation
            if (fullName == null || email == null || username == null || password == null || 
                role == null || phone == null || department == null) {
                responseMap.put("success", false);
                responseMap.put("message", "All fields are required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check if username or email already exists
            if (userDAO.findByUsername(username) != null) {
                responseMap.put("success", false);
                responseMap.put("message", "Username already exists");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            if (userDAO.findByEmail(email) != null) {
                responseMap.put("success", false);
                responseMap.put("message", "Email already registered");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Hash password
            String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

            // Create new user
            User user = new User(fullName, email, username, hashedPassword, role, phone, department);
            
            // Generate verification code (6 digits)
            String verificationCode = String.format("%06d", (int)(Math.random() * 1000000));
            user.setVerificationCode(verificationCode);
            user.setVerificationCodeExpiry(LocalDateTime.now().plusMinutes(15));

            // Save user to database (unverified status)
            User savedUser = userDAO.save(user);

            // Send verification email via Node.js service
            boolean emailSent = emailService.sendVerificationEmail(email, fullName, verificationCode);

            if (emailSent) {
                responseMap.put("success", true);
                responseMap.put("message", "Registration successful! Please check your email for verification code.");
                responseMap.put("userId", savedUser.getId());
            } else {
                // If email sending fails, delete the user from database
                userDAO.delete(savedUser.getId());
                responseMap.put("success", false);
                responseMap.put("message", "Registration failed. Could not send verification email. Please try again.");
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
