<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Forgot Password - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="login-container">
            <div class="login-card">
                <div class="login-header">
                    <i class="fas fa-key"></i>
                    <h1>Reset Password</h1>
                    <p>Enter your email to reset your password</p>
                </div>

                <!-- Step 1: Email Input -->
                <div id="step1" class="reset-step">
                    <form id="emailForm">
                        <div class="form-group">
                            <i class="fas fa-envelope"></i>
                            <input type="email" class="form-control" id="email" name="email"
                                placeholder="Enter your email address" required>
                        </div>
                        <button type="submit" class="login-btn">
                            <i class="fas fa-paper-plane"></i> Send Reset Code
                        </button>
                    </form>
                </div>

                <!-- Step 2: Verification Code Input -->
                <div id="step2" class="reset-step" style="display: none;">
                    <div class="alert alert-info">
                        <i class="fas fa-info-circle"></i>
                        A 6-digit reset code has been sent to <strong id="emailDisplay"></strong>.
                        The code will expire in 15 minutes.
                    </div>
                    <form id="verifyForm">
                        <div class="form-group">
                            <i class="fas fa-shield-alt"></i>
                            <input type="text" class="form-control" id="resetCode" name="resetCode"
                                placeholder="Enter 6-digit reset code" maxlength="6" required>
                        </div>
                        <button type="submit" class="login-btn">
                            <i class="fas fa-check"></i> Verify Code
                        </button>
                    </form>
                </div>

                <!-- Step 3: New Password Input -->
                <div id="step3" class="reset-step" style="display: none;">
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i>
                        Reset code verified! Now set your new password.
                    </div>
                    <form id="passwordForm">
                        <div class="form-group">
                            <i class="fas fa-lock"></i>
                            <input type="password" class="form-control" id="newPassword" name="newPassword"
                                placeholder="New Password (min 6 characters)" minlength="6" required>
                        </div>
                        <div class="form-group">
                            <i class="fas fa-lock"></i>
                            <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                                placeholder="Confirm New Password" minlength="6" required>
                        </div>
                        <button type="submit" class="login-btn">
                            <i class="fas fa-save"></i> Reset Password
                        </button>
                    </form>
                </div>

                <!-- Step 4: Success -->
                <div id="step4" class="reset-step" style="display: none;">
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i>
                        <strong>Password Reset Successfully!</strong>
                        <br>You can now login with your new password.
                    </div>
                    <a href="index.jsp" class="login-btn">
                        <i class="fas fa-sign-in-alt"></i> Go to Login
                    </a>
                </div>

                <div class="signup-link mt-3">
                    <a href="index.jsp"><i class="fas fa-arrow-left"></i> Back to Login</a>
                </div>

                <!-- Progress Indicator -->
                <div class="progress-indicator mt-4">
                    <div class="step-indicator">
                        <span class="step active" id="indicator1">1</span>
                        <span class="step" id="indicator2">2</span>
                        <span class="step" id="indicator3">3</span>
                        <span class="step" id="indicator4">4</span>
                    </div>
                </div>
            </div>
        </div>

        <style>
            .progress-indicator {
                text-align: center;
            }

            .step-indicator {
                display: flex;
                justify-content: center;
                gap: 10px;
            }

            .step {
                width: 30px;
                height: 30px;
                border-radius: 50%;
                background: #e9ecef;
                color: #6c757d;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: bold;
                transition: all 0.3s ease;
            }

            .step.active {
                background: #007bff;
                color: white;
            }

            .step.completed {
                background: #28a745;
                color: white;
            }

            .alert {
                border-radius: 10px;
                margin-bottom: 20px;
            }

            .form-group {
                position: relative;
                margin-bottom: 20px;
            }

            .form-group i {
                position: absolute;
                left: 15px;
                top: 50%;
                transform: translateY(-50%);
                color: #6c757d;
                z-index: 1;
            }

            .form-control {
                padding-left: 45px;
                border-radius: 25px;
                border: 2px solid #e9ecef;
                height: 50px;
                font-size: 16px;
            }

            .form-control:focus {
                border-color: #007bff;
                box-shadow: 0 0 0 0.2rem rgba(0, 123, 255, .25);
            }

            .login-btn {
                width: 100%;
                padding: 15px;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                border: none;
                border-radius: 25px;
                color: white;
                font-size: 16px;
                font-weight: 600;
                text-decoration: none;
                display: inline-block;
                text-align: center;
                transition: all 0.3s ease;
                cursor: pointer;
            }

            .login-btn:hover {
                transform: translateY(-2px);
                box-shadow: 0 8px 25px rgba(0, 0, 0, 0.2);
                color: white;
                text-decoration: none;
            }
        </style>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            let currentStep = 1;
            let userEmail = '';

            function showStep(step) {
                // Hide all steps
                for (let i = 1; i <= 4; i++) {
                    document.getElementById(`step${i}`).style.display = 'none';
                    document.getElementById(`indicator${i}`).classList.remove('active', 'completed');
                }

                // Show current step
                document.getElementById(`step${step}`).style.display = 'block';
                document.getElementById(`indicator${step}`).classList.add('active');

                // Mark previous steps as completed
                for (let i = 1; i < step; i++) {
                    document.getElementById(`indicator${i}`).classList.add('completed');
                }

                currentStep = step;
            }

            // Step 1: Send reset code
            document.getElementById('emailForm').addEventListener('submit', async function (e) {
                e.preventDefault();

                const email = document.getElementById('email').value;
                const submitBtn = e.target.querySelector('button');
                const originalText = submitBtn.innerHTML;

                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Sending...';
                submitBtn.disabled = true;

                try {
                    const response = await fetch('/api/password-reset/request', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: `email=${encodeURIComponent(email)}`
                    });

                    const result = await response.json();

                    if (result.success) {
                        userEmail = email;
                        document.getElementById('emailDisplay').textContent = email;
                        showStep(2);
                    } else {
                        alert('Error: ' + result.message);
                    }
                } catch (error) {
                    alert('Network error. Please try again.');
                    console.error('Error:', error);
                }

                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            });

            // Step 2: Verify reset code
            document.getElementById('verifyForm').addEventListener('submit', async function (e) {
                e.preventDefault();

                const resetCode = document.getElementById('resetCode').value;
                const submitBtn = e.target.querySelector('button');
                const originalText = submitBtn.innerHTML;

                if (resetCode.length !== 6) {
                    alert('Please enter a 6-digit code');
                    return;
                }

                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Verifying...';
                submitBtn.disabled = true;

                try {
                    const response = await fetch('/api/password-reset/verify', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: `email=${encodeURIComponent(userEmail)}&token=${encodeURIComponent(resetCode)}`
                    });

                    const result = await response.json();

                    if (result.success) {
                        showStep(3);
                    } else {
                        alert('Error: ' + result.message);
                    }
                } catch (error) {
                    alert('Network error. Please try again.');
                    console.error('Error:', error);
                }

                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            });

            // Step 3: Set new password
            document.getElementById('passwordForm').addEventListener('submit', async function (e) {
                e.preventDefault();

                const newPassword = document.getElementById('newPassword').value;
                const confirmPassword = document.getElementById('confirmPassword').value;
                const resetCode = document.getElementById('resetCode').value;
                const submitBtn = e.target.querySelector('button');
                const originalText = submitBtn.innerHTML;

                if (newPassword !== confirmPassword) {
                    alert('Passwords do not match');
                    return;
                }

                if (newPassword.length < 6) {
                    alert('Password must be at least 6 characters long');
                    return;
                }

                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Resetting...';
                submitBtn.disabled = true;

                try {
                    const response = await fetch('/api/password-reset/reset', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                        },
                        body: `email=${encodeURIComponent(userEmail)}&token=${encodeURIComponent(resetCode)}&newPassword=${encodeURIComponent(newPassword)}`
                    });

                    const result = await response.json();

                    if (result.success) {
                        showStep(4);
                    } else {
                        alert('Error: ' + result.message);
                    }
                } catch (error) {
                    alert('Network error. Please try again.');
                    console.error('Error:', error);
                }

                submitBtn.innerHTML = originalText;
                submitBtn.disabled = false;
            });

            // Auto-focus on input fields
            document.addEventListener('DOMContentLoaded', function () {
                document.getElementById('email').focus();
            });

            // Auto-move to next field for reset code
            document.getElementById('resetCode').addEventListener('input', function (e) {
                if (e.target.value.length === 6) {
                    document.getElementById('verifyForm').querySelector('button').focus();
                }
            });
        </script>
    </body>

    </html>