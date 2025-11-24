<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <!-- CACHE BUSTER: Updated $(Get-Date) for MySQL API integration -->
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Register - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <script type="text/javascript" src="https://cdn.jsdelivr.net/npm/@emailjs/browser@3/dist/email.min.js"></script>
        <script src="https://smtpjs.com/v3/smtp.js"></script>
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="login-container">
            <div class="login-card">
                <div class="login-header">
                    <i class="fas fa-user-plus"></i>
                    <h1>Create Account</h1>
                    <p>Register for a new account</p>
                </div>

                <form id="registerForm" action="" method="post" style="display: block;">
                    <div class="form-group">
                        <i class="fas fa-user"></i>
                        <input type="text" class="form-control" id="fullName" name="fullName" placeholder="Full Name"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-envelope"></i>
                        <input type="email" class="form-control" id="email" name="email" placeholder="Email Address"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-at"></i>
                        <input type="text" class="form-control" id="username" name="username" placeholder="Username"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" class="form-control" id="password" name="password" placeholder="Password"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                            placeholder="Confirm Password" required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-users"></i>
                        <select class="form-select" id="role" name="role" required style="padding-left: 45px;">
                            <option value="">Select Role</option>
                            <option value="teacher">Teacher</option>
                            <option value="student">Student</option>
                        </select>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-phone"></i>
                        <input type="tel" class="form-control" id="phone" name="phone" placeholder="Phone Number"
                            required>
                    </div>

                    <div class="form-group">
                        <i class="fas fa-building"></i>
                        <input type="text" class="form-control" id="department" name="department"
                            placeholder="Department/Program" required>
                    </div>

                    <div class="form-group">
                        <div class="form-check">
                            <input type="checkbox" class="form-check-input" id="terms" required>
                            <label class="form-check-label" for="terms">
                                I agree to the <a href="#" class="text-primary">Terms and Conditions</a>
                            </label>
                        </div>
                    </div>

                    <button type="submit" class="login-btn">Create Account</button>
                </form>

                <!-- Email Verification Form -->
                <form id="verificationForm" action="" method="post" style="display: none;">
                    <div class="alert alert-info">
                        <i class="fas fa-envelope"></i>
                        We've sent a verification code to your email address. Please enter it below to verify your
                        email.
                    </div>

                    <div class="form-group">
                        <i class="fas fa-key"></i>
                        <input type="text" class="form-control" id="verificationCode" name="verificationCode"
                            placeholder="Enter 6-digit verification code" maxlength="6" required>
                    </div>

                    <button type="submit" class="login-btn">Verify Email</button>

                    <div class="text-center mt-3">
                        <button type="button" class="btn btn-link" id="resendCode">Resend Code</button>
                    </div>
                </form>

                <div class="signup-link">
                    Already have an account? <a href="signin.jsp">Login here</a>
                </div>

                <div class="mt-3 text-center">
                    <small class="text-muted">
                        <i class="fas fa-info-circle"></i>
                        Your account will be reviewed by an administrator before activation.
                    </small>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            let currentUserId = null;

            // Wait for DOM to be ready, then set up event listeners
            document.addEventListener('DOMContentLoaded', function () {
                const registerForm = document.getElementById('registerForm');
                if (!registerForm) {
                    return;
                }

                // Registration form event listener
                registerForm.addEventListener('submit', function (e) {
                    e.preventDefault();
                    console.log('🚀 === REGISTRATION FORM SUBMITTED ===');

                    // Get values
                    const fullName = document.getElementById('fullName').value;
                    const email = document.getElementById('email').value;
                    const username = document.getElementById('username').value;
                    const password = document.getElementById('password').value;
                    const confirmPassword = document.getElementById('confirmPassword').value;
                    const role = document.getElementById('role').value;
                    const phone = document.getElementById('phone').value;
                    const department = document.getElementById('department').value;
                    const terms = document.getElementById('terms').checked;

                    console.log('📝 Form Data Collected:', {
                        fullName, email, username, password: '***', confirmPassword: '***',
                        role, phone, department, terms
                    });

                    // Quick validation
                    if (!terms) {
                        console.error('❌ Validation Failed: Terms not accepted');
                        alert('Accept terms first!');
                        return;
                    }
                    if (password !== confirmPassword) {
                        console.error('❌ Validation Failed: Passwords do not match');
                        alert('Passwords do not match!');
                        return;
                    }

                    console.log('✅ Validation passed, calling registration API...');
                    // Call the backend registration API
                    registerUserViaAPI(fullName, email, username, password, role, phone, department);
                });

                // Verification form handler setup
                const verificationForm = document.getElementById('verificationForm');
                if (verificationForm) {
                    console.log('✅ Verification form found, adding event listener...');

                    verificationForm.addEventListener('submit', function (e) {
                        e.preventDefault();
                        console.log('🚀 === EMAIL VERIFICATION FORM SUBMITTED ===');

                        const verificationCode = document.getElementById('verificationCode').value;
                        console.log('🔑 Verification code entered:', verificationCode);
                        console.log('🆔 Current User ID:', currentUserId);

                        if (!currentUserId) {
                            console.error('❌ Error: User ID not found!');
                            alert('Error: User ID not found. Please register again.');
                            return;
                        }

                        // Call email verification API
                        const verifyParams = new URLSearchParams();
                        verifyParams.append('verificationCode', verificationCode);
                        verifyParams.append('userId', currentUserId);

                        console.log('🚀 Sending verification request to /api/verify-email...');
                        console.log('📦 Verification data:', { verificationCode, userId: currentUserId });
                        console.log('🌐 Verification URL:', window.location.origin + '/api/verify-email');
                        console.log('📦 Verification URLSearchParams contents:');
                        for (let [key, value] of verifyParams.entries()) {
                            console.log(`  ${key}: ${value}`);
                        }

                        fetch('/api/verify-email', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded'
                            },
                            body: verifyParams
                        })
                            .then(response => {
                                console.log('📞 Verification API Response:', response.status, response.statusText);
                                return response.json();
                            })
                            .then(data => {
                                console.log('📊 Verification API Response Data:', data);

                                if (data.success) {
                                    console.log('✅ Email verification successful!', data.message);
                                    alert(data.message);
                                    window.location.href = 'index.jsp';
                                } else {
                                    console.error('❌ Email verification failed:', data.message);
                                    alert('Verification failed: ' + data.message);
                                }
                            })
                            .catch(error => {
                                console.error('❌ Verification API error:', error);
                                console.error('🔴 Error details:', error.stack || error);
                                alert('Verification failed. Please try again.');
                            });
                    });
                } else {
                    console.error('❌ Verification form not found!');
                }

                // Add resend button functionality
                const resendBtn = document.getElementById('resendCode');
                if (resendBtn) {
                    console.log('✅ Resend button found, adding event listener...');
                    resendBtn.addEventListener('click', function () {
                        console.log('🔄 Resend button clicked');
                        resendVerificationCode();
                    });
                }
            });

            // All event listeners are now consolidated in the main DOMContentLoaded block above

            // Note: Email sending is now handled by the registration API

            // Show professional error message with resend emphasis
            function showEmailError() {
                const alertDiv = document.querySelector('#verificationForm .alert');
                if (alertDiv) {
                    alertDiv.innerHTML = `
                    <i class="fas fa-exclamation-triangle"></i>
                    <strong>Email Delivery Failed</strong>
                    <br>We couldn't send the verification email to your address.
                    <div style="margin-top: 15px; background: #fff3cd; padding: 15px; border-radius: 5px; border: 1px solid #ffeaa7;">
                        <p style="margin: 0; color: #856404;"><strong>What to do next:</strong></p>
                        <ul style="margin: 10px 0 0 0; color: #856404;">
                            <li>Check your email address for typos</li>
                            <li>Click the <strong>"Resend Code"</strong> button below</li>
                            <li>Check your spam/junk folder</li>
                        </ul>
                    </div>
                `;
                    alertDiv.className = 'alert alert-warning';
                }

                // Make the resend button more prominent
                const resendBtn = document.getElementById('resendBtn');
                if (resendBtn) {
                    resendBtn.style.backgroundColor = '#dc3545';
                    resendBtn.style.borderColor = '#dc3545';
                    resendBtn.style.fontSize = '16px';
                    resendBtn.style.fontWeight = 'bold';
                    resendBtn.textContent = '🔄 Resend Verification Code';
                }
            }

            // Register user via MySQL backend API
            function registerUserViaAPI(fullName, email, username, password, role, phone, department) {
                console.log('🛠️ === CALLING REGISTRATION API ===');
                console.log('🏠 API Endpoint: /api/register');
                console.log('📝 Parameters:', { fullName, email, username, password: '***', role, phone, department });

                // Create URL-encoded data for registration API
                const params = new URLSearchParams();
                params.append('fullName', fullName);
                params.append('email', email);
                params.append('username', username);
                params.append('password', password);
                params.append('role', role);
                params.append('phone', phone);
                params.append('department', department);

                console.log('📦 URLSearchParams created successfully');

                // Call registration API
                console.log('🚀 Sending fetch request to /api/register...');
                console.log('🌐 Full URL:', window.location.origin + '/api/register');
                console.log('📦 URLSearchParams contents:');
                for (let [key, value] of params.entries()) {
                    console.log(`  ${key}: ${key === 'password' ? '***' : value}`);
                }

                fetch('/api/register', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params
                })
                    .then(response => {
                        console.log('📞 API Response received:', response.status, response.statusText);
                        console.log('🔗 Response URL:', response.url);
                        console.log('✅ Response OK:', response.ok);

                        if (!response.ok) {
                            console.error('❌ HTTP Error:', response.status, response.statusText);
                            throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                        }

                        return response.json();
                    })
                    .then(data => {
                        console.log('📊 Full API Response:', data);

                        if (data.success) {
                            console.log('✅ Registration successful:', data.message);
                            console.log('🆔 User ID assigned:', data.userId);

                            // Store user ID for verification
                            currentUserId = data.userId;
                            console.log('💾 Stored currentUserId:', currentUserId);

                            // Switch to verification form
                            console.log('🔄 Switching to verification form...');
                            document.getElementById('registerForm').style.display = 'none';
                            document.getElementById('verificationForm').style.display = 'block';
                            document.querySelector('.login-header h1').textContent = 'Verify Email';
                            document.querySelector('.login-header p').textContent = `Verification code sent to ${email}`;

                            // Show success message
                            console.log('💬 Showing email confirmation...');
                            showEmailSentConfirmation(email);
                        } else {
                            console.error('❌ Registration failed:', data.message);
                            alert('Registration failed: ' + data.message);
                        }
                    })
                    .catch(error => {
                        console.error('❌ Registration API error:', error);
                        console.error('🔴 Error details:', error.stack || error);
                        alert('Registration failed. Please try again.');
                    });
            }

            // Backend email service using Node.js server
            function sendViaBackend(email, fullName, verificationCode) {
                // Attempt to send to any email address
                fetch('http://localhost:3001/send-email', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        email: email,
                        fullName: fullName,
                        verificationCode: verificationCode
                    })
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            console.log('Email sent successfully via backend');
                            showEmailSentConfirmation(email);
                        } else {
                            console.error('Backend email failed:', data.message);
                            // Show error message and emphasize resend option
                            showEmailError();
                        }
                    })
                    .catch(error => {
                        console.error('Backend connection failed:', error);
                        // Show error message and emphasize resend option
                        showEmailError();
                    });
            }

            // Show professional email sent confirmation
            function showEmailSentConfirmation(email) {
                const alertDiv = document.querySelector('#verificationForm .alert');
                if (alertDiv) {
                    alertDiv.innerHTML = `
                    <i class="fas fa-check-circle"></i>
                    <strong>Verification email sent successfully!</strong>
                    <br>We've sent a verification code to <strong>${email}</strong>
                    <br><small class="text-muted">Please check your inbox and spam folder. The code expires in <span id="countdown">2:00</span> minutes.</small>
                `;
                    alertDiv.className = 'alert alert-success';

                    // Start countdown timer
                    startCountdownTimer();
                }
            }

            // Global timer variable to track current countdown
            let currentTimer = null;

            // Countdown timer function
            function startCountdownTimer() {
                // Clear any existing timer first
                if (currentTimer) {
                    console.log('🔄 Clearing previous timer...');
                    clearInterval(currentTimer);
                }

                let timeLeft = 2 * 60; // 2 minutes in seconds

                currentTimer = setInterval(function () {
                    const minutes = Math.floor(timeLeft / 60);
                    const seconds = timeLeft % 60;

                    const countdownElement = document.getElementById('countdown');
                    if (countdownElement) {
                        countdownElement.textContent = `${minutes}:${seconds.toString().padStart(2, '0')}`;
                    }

                    timeLeft--;

                    if (timeLeft < 0) {
                        clearInterval(currentTimer);
                        currentTimer = null; // Reset the global timer reference
                        if (countdownElement) {
                            countdownElement.textContent = 'EXPIRED';
                            countdownElement.style.color = 'red';
                            countdownElement.style.fontWeight = 'bold';
                        }
                    }
                }, 1000);
            }

            // Resend verification code function
            function resendVerificationCode() {
                if (!currentUserId) {
                    console.error('❌ Error: No user ID available for resend');
                    alert('Error: Unable to resend code. Please register again.');
                    return;
                }

                console.log('🔄 Resending verification code for user ID:', currentUserId);

                // Show loading state
                const resendBtn = document.getElementById('resendCode');
                const originalText = resendBtn ? resendBtn.textContent : '';
                if (resendBtn) {
                    resendBtn.disabled = true;
                    resendBtn.textContent = 'Sending...';
                }

                // Call resend API
                const params = new URLSearchParams();
                params.append('userId', currentUserId);

                fetch('/api/resend-verification', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params
                })
                    .then(response => response.json())
                    .then(data => {
                        console.log('📊 Resend API response:', data);

                        if (data.success) {
                            console.log('✅ New verification code sent successfully');
                            alert(data.message || 'New verification code sent to your email!');

                            // Reset countdown timer
                            startCountdownTimer();
                        } else {
                            console.error('❌ Failed to resend verification code:', data.message);
                            alert('Failed to resend code: ' + data.message);
                        }
                    })
                    .catch(error => {
                        console.error('❌ Resend API error:', error);
                        alert('Failed to resend verification code. Please try again.');
                    })
                    .finally(() => {
                        // Restore button state
                        if (resendBtn) {
                            resendBtn.disabled = false;
                            resendBtn.textContent = originalText;
                        }
                    });
            }
        </script>
    </body>

    </html>