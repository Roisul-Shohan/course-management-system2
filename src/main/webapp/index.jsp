<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="login-container">
            <div class="login-card">
                <div class="login-header">
                    <i class="fas fa-graduation-cap"></i>
                    <h1>Course Management System</h1>
                    <p>Welcome! Please login to continue.</p>
                </div>

                <form id="loginForm">
                    <div class="form-group">
                        <i class="fas fa-user"></i>
                        <input type="text" class="form-control" id="username" name="username" placeholder="Username"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" class="form-control" id="password" name="password" placeholder="Password"
                            required>
                    </div>

                    <div class="form-group">
                        <select class="form-control" id="role" name="role" required>
                            <option value="">Select Role</option>
                            <option value="admin">Administrator</option>
                            <option value="teacher">Teacher</option>
                            <option value="student">Student</option>
                        </select>
                    </div>

                    <button type="submit" class="login-btn">Login</button>
                </form>

                <div class="signup-link">
                    Don't have an account? <a href="register.jsp">Register here</a>
                    <br>
                    <a href="forgot-password.jsp"><i class="fas fa-key"></i> Forgot Password?</a>
                </div>


            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script src="js/init.js"></script>
        <script>
            document.getElementById('loginForm').addEventListener('submit', async function (e) {
                e.preventDefault();

                const username = document.getElementById('username').value.trim();
                const password = document.getElementById('password').value.trim();
                const role = document.getElementById('role').value;

                // Validate input
                if (!username || !password || !role) {
                    alert('Please fill in all fields.');
                    return;
                }

                // Show loading state
                const submitBtn = e.target.querySelector('button[type="submit"]');
                const originalText = submitBtn.textContent;
                submitBtn.disabled = true;
                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Logging in...';

                try {
                    // Call login API
                    const response = await fetch('/api/login', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: new URLSearchParams({
                            username: username,
                            password: password,
                            role: role.toUpperCase()
                        })
                    });

                    const result = await response.json();
                    console.log('Login response:', result);

                    if (result.success) {
                        console.log('Login successful, redirecting to:', result.redirectUrl);
                        console.log('🔍 DEBUG: Login result.user:', result.user);

                        // Create user object
                        const userData = {
                            username: username,
                            role: role.toUpperCase(),
                            fullName: result.user?.fullName || username,
                            id: result.user?.id || null
                        };

                        console.log('🔍 DEBUG: Created userData:', userData);

                        // Store user info in session storage for compatibility
                        sessionStorage.setItem('currentUser', JSON.stringify(userData));

                        // Store user info in localStorage based on role for concurrent sessions
                        if (role.toLowerCase() === 'student') {
                            localStorage.setItem('studentUser', JSON.stringify(userData));
                            if (result.token) {
                                localStorage.setItem('studentAuthToken', result.token);
                            }
                        } else if (role.toLowerCase() === 'teacher') {
                            localStorage.setItem('teacherUser', JSON.stringify(userData));
                            if (result.token) {
                                localStorage.setItem('teacherAuthToken', result.token);
                            }
                        }

                        if (result.sessionId) {
                            sessionStorage.setItem('sessionId', result.sessionId);
                            sessionStorage.setItem('clientSessionId', result.sessionId);
                        }
                        if (result.token) {
                            sessionStorage.setItem('authToken', result.token);
                        }

                        // Redirect to appropriate page
                        window.location.href = result.redirectUrl;
                    } else {
                        // Handle login errors
                        let errorMessage = result.message || 'Login failed. Please try again.';

                        // Provide specific error messages
                        if (result.message.includes('pending')) {
                            errorMessage = 'Your account is pending administrator approval. Please wait for approval or contact the administrator.';
                        } else if (result.message.includes('Invalid')) {
                            errorMessage = 'Invalid username, password, or role. Please check your credentials and try again.';
                        }

                        alert(errorMessage);
                    }
                } catch (error) {
                    console.error('Login error:', error);
                    alert('Network error. Please check your connection and try again.');
                } finally {
                    // Reset button state
                    submitBtn.disabled = false;
                    submitBtn.textContent = originalText;
                }
            });
        </script>
    </body>

    </html>