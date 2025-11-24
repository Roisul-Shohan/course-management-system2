package com.coursemanagement.servlet;

import com.coursemanagement.dao.UserDAO;
import com.coursemanagement.model.User;
import com.fasterxml.jackson.databind.ObjectMapper;

import io.github.cdimascio.dotenv.Dotenv;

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
import com.coursemanagement.util.AuthTokenManager;

@WebServlet("/api/login")
public class LoginServlet extends HttpServlet {
    private UserDAO userDAO;
    private ObjectMapper objectMapper;
    private Dotenv dotenv;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        objectMapper = new ObjectMapper();
        dotenv = Dotenv.configure().ignoreIfMissing().load();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String pathInfo = request.getPathInfo();
        System.out.println("DEBUG: LoginServlet doPost - pathInfo: " + pathInfo);
        System.out.println("DEBUG: LoginServlet doPost - requestURI: " + request.getRequestURI());

        try {
            if ("/restore-session".equals(pathInfo)) {
                System.out.println("DEBUG: Handling restore-session request");
                // Handle session restoration using token
                handleRestoreSession(request, response);
                return;
            } else {
                System.out.println("DEBUG: Handling regular login request");
                // Handle regular login
                handleLogin(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "Internal server error");
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }

    private void handleRestoreSession(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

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
                responseMap.put("success", false);
                responseMap.put("message", "Invalid or expired token");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            // Check role match
            if (!role.equalsIgnoreCase(user.getRole())) {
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
            errorResponse.put("message", "Failed to restore session");
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String role = request.getParameter("role");

            Map<String, Object> responseMap = new HashMap<>();

            if (username == null || password == null || role == null) {
                responseMap.put("success", false);
                responseMap.put("message", "Username, password, and role are required");
                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
                return;
            }

            User user;
            String adminUsername = dotenv.get("ADMIN_USERNAME", "admin");
            String adminPassword = dotenv.get("ADMIN_PASSWORD", "admin123");
            if (adminUsername.equals(username) && adminPassword.equals(password) && "admin".equalsIgnoreCase(role)) {
                // Hardcoded admin login bypass
                user = new User();
                user.setId(0L);
                user.setUsername("admin");
                user.setFullName("Administrator");
                user.setRole("admin");
            } else {
                // Normal authentication
                user = userDAO.findByUsername(username);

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

                // Check if role matches
                if (!role.equalsIgnoreCase(user.getRole())) {
                    responseMap.put("success", false);
                    responseMap.put("message", "Invalid role selected for this user");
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
            }

            // Create session with extended timeout and proper settings
            HttpSession session = request.getSession(true);
            session.setMaxInactiveInterval(30 * 60); // 30 minutes
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setAttribute("fullName", user.getFullName());
            session.setAttribute("lastAccess", System.currentTimeMillis());

            // Issue per-tab token for stable auth across multiple windows
            String token = AuthTokenManager.issueToken(user);

            // Determine redirect URL based on role
            String redirectUrl;
            switch (user.getRole().toLowerCase()) {
                case "admin":
                    redirectUrl = "admin.jsp";
                    break;
                case "teacher":
                    redirectUrl = "teacher.jsp";
                    break;
                case "student":
                    redirectUrl = "student.jsp";
                    break;
                default:
                    redirectUrl = "index.jsp";
                    break;
            }

            responseMap.put("success", true);
            responseMap.put("message", "Login successful");
            responseMap.put("role", user.getRole());
            responseMap.put("userId", user.getId());
            responseMap.put("fullName", user.getFullName());
            responseMap.put("redirectUrl", redirectUrl);
            responseMap.put("sessionId", session.getId());
            responseMap.put("token", token);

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
            errorResponse.put("message", "Internal server error");
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String pathInfo = request.getPathInfo();

        try {
            if ("/validate-session".equals(pathInfo) || pathInfo == null) {
                // Check if user has valid session
                HttpSession session = request.getSession(false);
                Map<String, Object> responseMap = new HashMap<>();

                if (session != null && session.getAttribute("user") != null) {
                    User user = (User) session.getAttribute("user");

                    // Update last access time
                    session.setAttribute("lastAccess", System.currentTimeMillis());

                    // Return user information
                    Map<String, Object> userMap = new HashMap<>();
                    userMap.put("id", user.getId());
                    userMap.put("username", user.getUsername());
                    userMap.put("fullName", user.getFullName());
                    userMap.put("role", user.getRole());

                    responseMap.put("success", true);
                    responseMap.put("authenticated", true);
                    responseMap.put("user", userMap);
                    responseMap.put("sessionId", session.getId());
                } else {
                    responseMap.put("success", true);
                    responseMap.put("authenticated", false);
                    responseMap.put("message", "No valid session");
                }

                response.getWriter().write(objectMapper.writeValueAsString(responseMap));
            } else {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Endpoint not found\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            Map<String, Object> errorResponse = new HashMap<>();
            errorResponse.put("success", false);
            errorResponse.put("message", "Internal server error");
            response.getWriter().write(objectMapper.writeValueAsString(errorResponse));
        }
    }
}
