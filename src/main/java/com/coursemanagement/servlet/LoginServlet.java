package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.User;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/login")
public class LoginServlet extends HttpServlet {
    private UserDAO userDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String username = request.getParameter("username");
            String password = request.getParameter("password");

            Map<String, Object> responseMap = new HashMap<>();

            if (username == null || password == null) {
                responseMap.put("success", false);
                responseMap.put("message", "Username and password are required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Find user by username
            User user = userDAO.findByUsername(username);
            
            if (user == null) {
                responseMap.put("success", false);
                responseMap.put("message", "Invalid username or password");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check if email is verified
            if (!user.isEmailVerified()) {
                responseMap.put("success", false);
                responseMap.put("message", "Please verify your email address before logging in");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check if user is approved
            if (!"approved".equals(user.getStatus())) {
                responseMap.put("success", false);
                responseMap.put("message", "Your account is pending admin approval");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Verify password
            if (!BCrypt.checkpw(password, user.getPassword())) {
                responseMap.put("success", false);
                responseMap.put("message", "Invalid username or password");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Create session
            HttpSession session = request.getSession();
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setAttribute("fullName", user.getFullName());

            responseMap.put("success", true);
            responseMap.put("message", "Login successful");
            responseMap.put("role", user.getRole());
            responseMap.put("userId", user.getId());
            responseMap.put("fullName", user.getFullName());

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
