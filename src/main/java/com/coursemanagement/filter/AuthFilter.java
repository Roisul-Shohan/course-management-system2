package com.coursemanagement.filter;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.List;

public class AuthFilter implements Filter {

    private static final List<String> PUBLIC_PATHS = Arrays.asList(
        "/index.jsp",
        "/register.jsp",
        "/forgot-password.jsp",
        "/email-verification.jsp",
        "/css/",
        "/js/",
        "/api/login",
        "/api/register",
        "/api/verify-email",
        "/api/resend-verification",
        "/api/forgot-password",
        "/api/reset-password"
    );

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Filter initialization
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();
        String path = requestURI.substring(contextPath.length());

        // Allow public paths
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        // Check if user is logged in
        HttpSession session = httpRequest.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            // Redirect to login page
            httpResponse.sendRedirect(contextPath + "/index.jsp");
            return;
        }

        // User is authenticated, continue with request
        chain.doFilter(request, response);
    }

    private boolean isPublicPath(String path) {
        return PUBLIC_PATHS.stream().anyMatch(publicPath ->
            path.startsWith(publicPath) || path.equals(publicPath)
        );
    }

    @Override
    public void destroy() {
        // Filter cleanup
    }
}