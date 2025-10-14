package com.coursemanagement.servlet;

import com.coursemanagement.model.User;
import com.coursemanagement.util.AuthTokenManager;
import com.fasterxml.jackson.databind.ObjectMapper;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/session/restore")
public class SessionRestoreServlet extends HttpServlet {
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        objectMapper = new ObjectMapper();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        System.out.println("DEBUG: SessionRestoreServlet - Received restore request");
        
        try {
            // Read JSON body
            StringBuilder jsonBuffer = new StringBuilder();
            String line;
            while ((line = request.getReader().readLine()) != null) {
                jsonBuffer.append(line);
            }
            
            @SuppressWarnings("unchecked")
            Map<String, String> requestData = objectMapper.readValue(jsonBuffer.toString(), Map.class);
            
            String token = requestData.get("token");
            String role = requestData.get("role");
            
            System.out.println("DEBUG: SessionRestoreServlet - Token: " + (token != null ? "present" : "null"));
            System.out.println("DEBUG: SessionRestoreServlet - Role: " + role);
            
            Map<String, Object> responseMap = new HashMap<>();
            
            if (token == null || role == null) {
                responseMap.put("success", false);
                responseMap.put("message", "Token and role are required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }
            
            // Validate token
            User user = AuthTokenManager.validate(token);
            if (user == null) {
                System.out.println("DEBUG: SessionRestoreServlet - Token validation failed");
                responseMap.put("success", false);
                responseMap.put("message", "Invalid or expired token");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }
            
            System.out.println("DEBUG: SessionRestoreServlet - Token validated for user: " + user.getUsername());
            
            // Check role match
            if (!role.equalsIgnoreCase(user.getRole())) {
                System.out.println("DEBUG: SessionRestoreServlet - Role mismatch. Expected: " + role + ", Got: " + user.getRole());
                responseMap.put("success", false);
                responseMap.put("message", "Token role mismatch");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }
            
            // Create new session
            HttpSession session = request.getSession(true);
            session.setMaxInactiveInterval(30 * 60); // 30 minutes
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setAttribute("fullName", user.getFullName());
            session.setAttribute("lastAccess", System.currentTimeMillis());
            
            // Issue new token
            String newToken = AuthTokenManager.issueToken(user);
            
            System.out.println("DEBUG: SessionRestoreServlet - Session restored successfully for user: " + user.getUsername());
            
            // Return success response
            responseMap.put("success", true);
            responseMap.put("message", "Session restored successfully");
            responseMap.put("sessionId", session.getId());
            responseMap.put("token", newToken);
            
            // Add user object for frontend
            Map<String, Object> userMap = new HashMap<>();
            userMap.put("id", user.getId());
            userMap.put("username", user.getUsername());
            userMap.put("fullName", user.getFullName());
            userMap.put("role", user.getRole());
            responseMap.put("user", userMap);
            
            response.getWriter().write(objectMapper.writeValueAsString(responseMap));
            
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "Failed to restore session: " + e.getMessage());
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }
}
