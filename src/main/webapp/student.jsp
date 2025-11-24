<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Student Dashboard - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body class="bg-light">
        <nav class="navbar navbar-expand-lg navbar-dark bg-success">
            <div class="container">
                <a class="navbar-brand" href="#"><i class="fas fa-graduation-cap"></i> Course Management System</a>
                <div class="navbar-nav ms-auto d-flex align-items-center">
                    <div class="d-flex align-items-center me-3">
                        <div class="position-relative">
                            <img id="navbarProfilePic"
                                src="data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNDAiIGhlaWdodD0iNDAiIHZpZXdCb3g9IjAgMCA0MCA0MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iMjAiIGN5PSIyMCIgcj0iMjAiIGZpbGw9IiMyOGE3NDUiLz4KPHRleHQgeD0iMjAiIHk9IjI3IiBmb250LWZhbWlseT0iQXJpYWwiIGZvbnQtc2l6ZT0iMjAiIGZpbGw9IndoaXRlIiB0ZXh0LWFuY2hvcj0ibWlkZGxlIj5VPC90ZXh0Pgo8L3N2Zz4="
                                class="rounded-circle border border-2 border-white me-2"
                                style="width: 40px; height: 40px; object-fit: cover; box-shadow: 0 2px 4px rgba(0,0,0,0.1);"
                                alt="Profile">
                            <div class="position-absolute bottom-0 end-0 bg-success rounded-circle border border-2 border-white"
                                style="width: 12px; height: 12px;"></div>
                        </div>
                        <div>
                            <div class="text-white fw-bold small mb-0">Welcome </div>
                            <div class="text-white-50 small" id="studentName">Student</div>
                        </div>
                    </div>
                    <a class="nav-link text-white" href="index.jsp">Logout</a>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <div class="row">
                <div class="col-md-12">
                    <h2><i class="fas fa-user-graduate"></i> Student Dashboard</h2>
                    <hr>
                </div>
            </div>

            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card bg-success text-white">
                        <div class="card-body">
                            <h5 class="card-title">Enrolled Courses</h5>
                            <h2 id="enrolledCount">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-info text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Credits</h5>
                            <h2 id="totalCredits">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-warning text-white">
                        <div class="card-body">
                            <h5 class="card-title">Pending Assignments</h5>
                            <h2 id="pendingAssignments">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-primary text-white">
                        <div class="card-body">
                            <h5 class="card-title">Current GPA</h5>
                            <h2 id="currentGPA">0.0</h2>
                        </div>
                    </div>
                </div>
            </div>



            <div class="row">
                <div class="col-md-8">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-book"></i> My Enrolled Courses</h5>
                        </div>
                        <div class="card-body">
                            <div id="enrolledCoursesTable">
                                <!-- Enrolled courses will be loaded here dynamically -->
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-tools"></i> Student Actions</h5>
                        </div>
                        <div class="card-body">
                            <button class="btn btn-primary w-100 mb-3"
                                onclick="console.log('🔘 Button clicked!'); openStudentActionCenter();">
                                <i class="fas fa-graduation-cap"></i> Student Action Center
                            </button>
                            <button class="btn btn-info w-100 mb-3" onclick="openProfileModal()">
                                <i class="fas fa-user"></i> My Profile
                            </button>
                            <button class="btn btn-warning w-100 mb-3" onclick="openChangePasswordModal()">
                                <i class="fas fa-key"></i> Change Password
                            </button>
                            <button class="btn btn-secondary w-100" onclick="toggleDarkMode()">
                                <i class="fas fa-moon"></i> Toggle Dark Mode
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Notifications Section (moved below enrolled courses and actions) -->
            <div class="row my-5">
                <div class="col-md-12">
                    <div class="card">
                        <div class="card-header bg-gradient"
                            style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
                            <h5 class="text-white mb-0"><i class="fas fa-bell"></i> Notifications & Messages</h5>
                        </div>
                        <div class="card-body">
                            <div id="notificationsContainer">
                                <!-- Notifications will be loaded here -->
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            // Personalize the dashboard based on logged-in user
            document.addEventListener('DOMContentLoaded', async function () {
                // Keep the server session alive while page is open
                setInterval(async () => {
                    try {
                        const response = await fetch('/api/login', {
                            method: 'GET',
                            credentials: 'same-origin',
                            headers: { 'Cache-Control': 'no-cache' }
                        });

                        if (response.ok) {
                            const sessionData = await response.json();
                            if (sessionData.success && sessionData.authenticated && sessionData.user) {
                                // Just keep session alive, don't check for changes automatically
                                console.log('✅ Session keep-alive successful');
                            } else {
                                // Session expired
                                console.log('❌ Session expired in background, redirecting to login...');
                                clearSession();
                                window.location.href = 'index.jsp';
                            }
                        }
                    } catch (e) {
                        console.warn('Session keep-alive failed:', e);
                    }
                }, 4 * 60 * 1000); // Check every 4 minutes (less frequent)
                // Apply saved theme (stored as simple darkMode flag)
                const darkMode = localStorage.getItem('darkMode') === 'true';
                applyTheme(darkMode);

                // Check for stored student session first (supports concurrent sessions)
                const storedStudentUser = localStorage.getItem('studentUser');
                if (storedStudentUser) {
                    try {
                        const studentUser = JSON.parse(storedStudentUser);
                        console.log('🔍 Found stored student session:', studentUser.username);

                        // Verify this is still a valid student session
                        if (studentUser.role && studentUser.role.toLowerCase() === 'student') {
                            // Update sessionStorage with student data
                            sessionStorage.setItem('currentUser', JSON.stringify(studentUser));
                            sessionStorage.setItem('lastValidation', Date.now().toString());

                            // Restore auth token if available
                            const storedToken = localStorage.getItem('studentAuthToken');
                            if (storedToken) {
                                sessionStorage.setItem('authToken', storedToken);
                            }

                            // Update UI
                            document.getElementById('studentName').textContent = studentUser.fullName || studentUser.username;
                            document.title = `${studentUser.fullName || studentUser.username} - Student Dashboard - Course Management System`;

                            // Always fetch fresh profile data to get updated profile picture
                            console.log('DEBUG: Using stored session, but fetching fresh profile data...');
                            try {
                                const profileResponse = await fetch('/api/student/profile', { credentials: 'same-origin' });
                                if (profileResponse.ok) {
                                    const profileResult = await profileResponse.json();
                                    if (profileResult.success) {
                                        const freshUser = profileResult.user;
                                        console.log('DEBUG: Fresh profile data:', freshUser.profilePicture ? 'has picture' : 'no picture');

                                        // Update navbar with fresh profile picture
                                        updateNavbarProfilePicture(freshUser.profilePicture, freshUser.fullName || freshUser.username);

                                        // Update stored session with fresh data
                                        studentUser.profilePicture = freshUser.profilePicture;
                                        localStorage.setItem('studentUser', JSON.stringify(studentUser));
                                    }
                                }
                            } catch (error) {
                                console.error('Error fetching fresh profile:', error);
                                // Fallback to stored data
                                updateNavbarProfilePicture(studentUser.profilePicture, studentUser.fullName || studentUser.username);
                            }

                            console.log('✅ Using stored student session, loading data...');
                            console.log('🔍 DEBUG: Current user in sessionStorage:', sessionStorage.getItem('currentUser'));

                            // Small delay to ensure sessionStorage is set before loading data
                            setTimeout(async () => {
                                await loadStudentData();
                            }, 100);
                            return; // Skip server validation for stored sessions
                        }
                    } catch (e) {
                        console.warn('Invalid stored student data:', e);
                        localStorage.removeItem('studentUser');
                    }
                }

                // Fallback to server-side session validation
                try {
                    console.log('🔍 No stored session, validating server session...');
                    const clientSessionId = sessionStorage.getItem('clientSessionId') || '';
                    const authToken = sessionStorage.getItem('authToken') || '';

                    const sessionResponse = await fetch('/api/login', {
                        method: 'GET',
                        credentials: 'same-origin',
                        headers: {
                            'Cache-Control': 'no-cache',
                            'X-Client-SessionId': clientSessionId,
                            'X-Auth-Token': authToken
                        }
                    });
                    console.log('📡 Session validation response:', sessionResponse.status);

                    if (sessionResponse.ok) {
                        const sessionData = await sessionResponse.json();
                        console.log('📊 Session data:', sessionData);

                        if (sessionData.success && sessionData.authenticated && sessionData.user) {
                            // Valid server session exists
                            const user = sessionData.user;

                            // Check if user is a student
                            if (user.role.toLowerCase() !== 'student') {
                                console.error('❌ User is not a student, redirecting to login');
                                clearSession();
                                window.location.href = 'index.jsp';
                                return;
                            }

                            // Store student session in localStorage for concurrent access
                            localStorage.setItem('studentUser', JSON.stringify(user));
                            if (sessionData.token) {
                                localStorage.setItem('studentAuthToken', sessionData.token);
                            }

                            // Update sessionStorage with fresh data and session info
                            sessionStorage.setItem('currentUser', JSON.stringify(user));
                            if (sessionData.sessionId) {
                                sessionStorage.setItem('sessionId', sessionData.sessionId);
                                sessionStorage.setItem('clientSessionId', sessionData.sessionId);
                            }
                            if (sessionData.token) {
                                sessionStorage.setItem('authToken', sessionData.token);
                            }
                            sessionStorage.setItem('lastValidation', Date.now().toString());

                            // Update UI
                            document.getElementById('studentName').textContent = user.fullName || user.username;
                            document.title = `${user.fullName || user.username} - Student Dashboard - Course Management System`;

                            // Update navbar profile picture
                            updateNavbarProfilePicture(user.profilePicture, user.fullName || user.username);

                            console.log('DEBUG: Server session - profile picture:', user.profilePicture ? 'present' : 'null');

                            console.log('DEBUG: Loaded profile picture from database:', user.profilePicture ? user.profilePicture.substring(0, 50) + '...' : 'null');
                            console.log('DEBUG: User fullName:', user.fullName, 'username:', user.username);

                            console.log('DEBUG: Loaded profile picture from database:', user.profilePicture);

                            console.log('✅ Session validated, loading student data...');
                            // Load student data from backend
                            await loadStudentData();

                        } else {
                            // No valid server session
                            console.error('❌ No valid server session, redirecting to login');
                            clearSession();
                            window.location.href = 'index.jsp';
                            return;
                        }
                    } else if (sessionResponse.status === 401 || sessionResponse.status === 403) {
                        console.error('❌ Session expired or unauthorized:', sessionResponse.status);
                        clearSession();
                        window.location.href = 'index.jsp';
                        return;
                    } else {
                        console.error('❌ Session validation failed:', sessionResponse.status);
                        // Don't redirect immediately on server errors, show error instead
                        showError('Failed to validate session. Please refresh the page.');
                    }
                } catch (error) {
                    console.error('❌ Error validating session:', error);
                    // Network error - don't redirect immediately, show error instead
                    showError('Connection error. Please check your internet and refresh the page.');
                    return;
                }
            });

            function applyTheme(isDarkMode) {
                const body = document.body;
                if (isDarkMode) {
                    body.classList.add('dark-mode');
                    body.classList.remove('light-mode');
                } else {
                    body.classList.add('light-mode');
                    body.classList.remove('dark-mode');
                }
            }

            function clearSession() {
                sessionStorage.removeItem('currentUser');
                sessionStorage.removeItem('sessionId');
                sessionStorage.removeItem('clientSessionId');
                sessionStorage.removeItem('authToken');
                sessionStorage.removeItem('lastValidation');
                localStorage.removeItem('studentUser'); // Clear stored student session
                localStorage.removeItem('studentAuthToken'); // Clear stored student token
                console.log('🧹 Session data cleared');
            }

            async function restoreStudentSession() {
                const storedStudentUser = localStorage.getItem('studentUser');
                const storedToken = localStorage.getItem('studentAuthToken');

                if (!storedStudentUser || !storedToken) {
                    console.log('❌ No stored student session or token available');
                    return false;
                }

                try {
                    console.log('🔄 Attempting to restore student session with token...');

                    // Try to restore session using token
                    const response = await fetch('/api/session/restore', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            token: storedToken,
                            role: 'student'
                        })
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            console.log('✅ Student session restored successfully');

                            // Update sessionStorage with fresh data
                            sessionStorage.setItem('currentUser', JSON.stringify(result.user));
                            sessionStorage.setItem('sessionId', result.sessionId);
                            sessionStorage.setItem('clientSessionId', result.sessionId);
                            sessionStorage.setItem('authToken', result.token);
                            sessionStorage.setItem('lastValidation', Date.now().toString());

                            return true;
                        }
                    }

                    console.log('❌ Failed to restore session:', response.status);
                    return false;
                } catch (error) {
                    console.error('❌ Error restoring session:', error);
                    return false;
                }
            }

            async function loadStudentData() {
                try {
                    // Load dashboard stats
                    await loadDashboardStats();

                    // Load enrolled courses
                    await loadEnrolledCourses();

                    // Load notifications/announcements
                    await loadNotifications();

                } catch (error) {
                    console.error('Error loading student data:', error);
                    showError('Failed to load student data. Please refresh the page.');
                }
            }

            async function loadDashboardStats() {
                try {
                    console.log('🔍 DEBUG: Loading dashboard stats...');
                    const response = await fetch('/api/student/dashboard-stats', { credentials: 'same-origin' });
                    console.log('🔍 DEBUG: Dashboard stats response status:', response.status);

                    if (!response.ok) {
                        throw new Error(`Failed to fetch dashboard stats: ${response.status}`);
                    }

                    const result = await response.json();
                    console.log('🔍 DEBUG: Dashboard stats result:', result);

                    if (result.success) {
                        const stats = result.stats;
                        console.log('🔍 DEBUG: Dashboard stats data:', stats);
                        document.getElementById('enrolledCount').textContent = stats.enrolledCoursesCount || 0;
                        document.getElementById('totalCredits').textContent = stats.totalCredits || 0;
                        document.getElementById('pendingAssignments').textContent = stats.pendingAssignments || 0;
                        document.getElementById('currentGPA').textContent = stats.currentGPA || '0.0';
                        console.log('✅ Dashboard stats loaded successfully');
                    } else {
                        throw new Error(result.message || 'Failed to load dashboard stats');
                    }
                } catch (error) {
                    console.error('❌ Error loading dashboard stats:', error);

                    // Check if it's an authentication error and we have stored user data
                    if ((error.message.includes('401') || error.message.includes('403')) && localStorage.getItem('studentUser')) {
                        console.log('🔄 Server session unavailable, attempting to restore...');

                        // Try to restore the session
                        const restored = await restoreStudentSession();
                        if (restored) {
                            console.log('✅ Session restored, retrying dashboard stats...');
                            // Retry the call
                            return await loadDashboardStats();
                        } else {
                            console.log('❌ Session restoration failed, showing offline mode...');
                            // Show mock data for offline mode
                            document.getElementById('enrolledCount').textContent = '--';
                            document.getElementById('totalCredits').textContent = '--';
                            document.getElementById('pendingAssignments').textContent = '--';
                            document.getElementById('currentGPA').textContent = '--';

                            // Show a message that data is in offline mode
                            const statsContainer = document.querySelector('.row.mb-4');
                            if (statsContainer && !statsContainer.querySelector('.offline-notice')) {
                                const notice = document.createElement('div');
                                notice.className = 'alert alert-warning offline-notice';
                                notice.innerHTML = '<i class="fas fa-wifi"></i> <strong>Offline Mode:</strong> Some data may not be current. Please refresh the page to sync with server.';
                                statsContainer.appendChild(notice);
                            }
                        }
                    } else {
                        // Set default values on error
                        document.getElementById('enrolledCount').textContent = '0';
                        document.getElementById('totalCredits').textContent = '0';
                        document.getElementById('pendingAssignments').textContent = '0';
                        document.getElementById('currentGPA').textContent = '0.0';
                    }
                }
            }

            async function loadEnrolledCourses() {
                const container = document.getElementById('enrolledCoursesTable');
                console.log('🔍 DEBUG: Loading enrolled courses...');

                try {
                    const response = await fetch('/api/student/enrolled-courses', { credentials: 'same-origin' });
                    console.log('🔍 DEBUG: Enrolled courses response status:', response.status);

                    if (!response.ok) {
                        throw new Error(`Failed to fetch enrolled courses: ${response.status}`);
                    }

                    const result = await response.json();
                    console.log('🔍 DEBUG: Enrolled courses result:', result);

                    if (result.success) {
                        const enrolledCourses = result.courses;
                        console.log('🔍 DEBUG: Enrolled courses data:', enrolledCourses);

                        if (enrolledCourses.length === 0) {
                            container.innerHTML = '<p class="text-muted">You are not enrolled in any courses yet. <button class="btn btn-primary btn-sm" onclick="showAvailableCourses()">Browse Available Courses</button></p>';
                            return;
                        }

                        let html = `
                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>Course Code</th>
                                    <th>Title</th>
                                    <th>Teacher</th>
                                    <th>Credits</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                    `;

                        enrolledCourses.forEach(course => {
                            html += `
                            <tr>
                                <td><strong>${course.courseCode}</strong></td>
                                <td>${course.courseName}</td>
                                <td>${course.teacherName || 'TBD'}</td>
                                <td>${course.credits}</td>
                                <td>
                                    <button class="btn btn-sm btn-info me-1" onclick="viewCourseDetailsModal('${course.courseCode}', '${course.courseName}', '${course.teacherName || 'TBD'}', '${course.credits}', '${course.description || 'No description available'}')" title="View Course Details">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button class="btn btn-sm btn-danger" onclick="dropSpecificCourse('${course.courseCode}', '${course.courseName}')" title="Drop This Course">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </td>
                            </tr>
                        `;
                        });

                        html += '</tbody></table>';
                        container.innerHTML = html;
                    } else {
                        throw new Error(result.message || 'Failed to load enrolled courses');
                    }
                } catch (error) {
                    console.error('Error loading enrolled courses:', error);

                    // Check if it's an authentication error and we have stored user data
                    if ((error.message.includes('401') || error.message.includes('403')) && localStorage.getItem('studentUser')) {
                        console.log('🔄 Server session unavailable for enrolled courses, showing offline mode...');
                        container.innerHTML = `
                            <div class="alert alert-warning">
                                <i class="fas fa-wifi"></i> <strong>Offline Mode:</strong> Cannot load enrolled courses. 
                                Your session may have expired. Please refresh the page or log in again.
                            </div>
                        `;
                    } else {
                        container.innerHTML = '<p class="text-danger">Failed to load enrolled courses. Please try again.</p>';
                    }
                }
            }

            async function showAvailableCourses() {
                try {
                    const response = await fetch('/api/student/available-courses', { credentials: 'same-origin' });
                    if (!response.ok) {
                        throw new Error('Failed to fetch available courses');
                    }

                    const result = await response.json();
                    if (result.success) {
                        const availableCourses = result.courses;

                        if (availableCourses.length === 0) {
                            showNoCoursesModal();
                            return;
                        }

                        showCourseSelectionModal(availableCourses);
                    } else {
                        throw new Error(result.message || 'Failed to load available courses');
                    }
                } catch (error) {
                    console.error('Error loading available courses:', error);
                    alert('Failed to load available courses. Please try again.');
                }
            }

            function showNoCoursesModal() {
                const modalHTML = `
                <div class="modal fade" id="noCoursesModal" tabindex="-1">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content">
                            <div class="modal-header bg-warning text-dark">
                                <h5 class="modal-title">
                                    <i class="fas fa-info-circle"></i> No Available Courses
                                </h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body text-center">
                                <div class="mb-3">
                                    <i class="fas fa-graduation-cap fa-3x text-muted mb-3"></i>
                                    <h6>No courses available for enrollment</h6>
                                    <p class="text-muted">You are already enrolled in all available courses, or there are currently no new courses available for enrollment.</p>
                                </div>
                            </div>
                            <div class="modal-footer justify-content-center">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">OK</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('noCoursesModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('noCoursesModal'));
                modal.show();
            }

            function showCourseSelectionModal(courses) {
                const modalHTML = `
                <div class="modal fade" id="courseSelectionModal" tabindex="-1">
                    <div class="modal-dialog modal-lg">
                        <div class="modal-content">
                            <div class="modal-header bg-primary text-white">
                                <h5 class="modal-title">
                                    <i class="fas fa-plus-circle"></i> Course Enrollment
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <p class="mb-3">Select a course to enroll in:</p>
                                <div class="row">
                                    ${courses.map(course => `
                                        <div class="col-md-6 mb-3">
                                            <div class="card h-100 course-card" data-course-code="${course.courseCode}" style="cursor: pointer; transition: all 0.3s;" 
                                                 onmouseover="this.style.transform='translateY(-2px)'; this.style.boxShadow='0 4px 15px rgba(0,0,0,0.1)'" 
                                                 onmouseout="this.style.transform='none'; this.style.boxShadow='none'">
                                                <div class="card-body">
                                                    <div class="d-flex justify-content-between align-items-start mb-2">
                                                        <h6 class="card-title text-primary mb-0">
                                                            <strong>${course.courseCode}</strong>
                                                        </h6>
                                                        <span class="badge bg-info">${course.credits} Credits</span>
                                                    </div>
                                                    <h6 class="card-subtitle mb-2 text-dark">${course.courseName}</h6>
                                                    <p class="card-text text-muted small">
                                                        <i class="fas fa-user"></i> <strong>Teacher:</strong> ${course.teacherName || 'TBD'}
                                                    </p>
                                                    ${course.description ? `<p class="card-text small">${course.description}</p>` : ''}
                                                    <div class="text-end">
                                                        <button class="btn btn-primary btn-sm" onclick="selectCourse('${course.courseCode}')">
                                                            <i class="fas fa-plus"></i> Enroll
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    `).join('')}
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('courseSelectionModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('courseSelectionModal'));
                modal.show();
            }

            async function selectCourse(courseCode) {
                // Close the modal
                const modal = bootstrap.Modal.getInstance(document.getElementById('courseSelectionModal'));
                if (modal) modal.hide();

                // Enroll in the selected course
                await enrollInCourse(courseCode);
            }

            async function enrollInCourse(courseCode) {
                try {
                    const response = await fetch('/api/student/enroll', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        credentials: 'same-origin',
                        body: new URLSearchParams({
                            courseCode: courseCode
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        alert(`Successfully enrolled in course: ${courseCode}`);
                        // Refresh dashboard data
                        await loadStudentData();
                    } else {
                        alert(result.message || 'Failed to enroll in course');
                    }
                } catch (error) {
                    console.error('Error enrolling in course:', error);
                    alert('Failed to enroll in course. Please try again.');
                }
            }

            async function dropCourseConfirm(courseCode, courseName) {
                await dropCourse(courseCode);
            }

            async function dropCourse(courseCode) {
                try {
                    const response = await fetch('/api/student/drop', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: new URLSearchParams({
                            courseCode: courseCode
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Refresh dashboard data silently
                        await loadStudentData();
                    } else {
                        alert(result.message || 'Failed to drop course');
                    }
                } catch (error) {
                    console.error('Error dropping course:', error);
                    alert('Failed to drop course. Please try again.');
                }
            }

            async function loadNotifications() {
                const container = document.getElementById('notificationsContainer');

                try {
                    console.log('🔔 Loading student announcements...');
                    const response = await fetch('/api/student/announcements');
                    console.log('📡 Announcements API response status:', response.status);

                    if (!response.ok) {
                        console.error('❌ Announcements API failed with status:', response.status);
                        throw new Error('Failed to fetch announcements');
                    }

                    const result = await response.json();
                    console.log('📊 Announcements API result:', result);

                    if (result.success) {
                        const announcements = result.announcements;
                        console.log('📢 Received announcements:', announcements);

                        if (announcements.length === 0) {
                            container.innerHTML = '<p class="text-muted"><i class="fas fa-info-circle"></i> No new notifications.</p>';
                            return;
                        }

                        let html = '';
                        announcements.forEach(announcement => {
                            const isUrgent = announcement.urgent || announcement.priority === 'high';
                            const urgentClass = isUrgent ? 'border-danger bg-light' : '';
                            const urgentIcon = isUrgent ? '<i class="fas fa-exclamation-triangle text-danger"></i> ' : '<i class="fas fa-bell text-info"></i> ';

                            // Format date to match teacher announcements format (YYYY-MM-DD HH:MMam/pm)
                            let dateStr = 'Recently';
                            const createdAt = announcement.createdAt || announcement.createdDate;
                            if (createdAt) {
                                try {
                                    let date;
                                    // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                                    if (Array.isArray(createdAt) && createdAt.length >= 3) {
                                        date = new Date(
                                            createdAt[0],
                                            createdAt[1] - 1, // Month is 0-indexed in JS Date
                                            createdAt[2],
                                            createdAt[3] || 0,
                                            createdAt[4] || 0,
                                            createdAt[5] || 0
                                        );
                                    } else {
                                        // Handle string format
                                        date = new Date(createdAt);
                                    }

                                    if (!isNaN(date.getTime())) {
                                        // Format date as YYYY-MM-DD HH:MMam/pm (same as teacher announcements)
                                        const year = date.getFullYear();
                                        const month = String(date.getMonth() + 1).padStart(2, '0');
                                        const day = String(date.getDate()).padStart(2, '0');

                                        // Format time as HH:MMam/pm
                                        const hours = date.getHours();
                                        const minutes = String(date.getMinutes()).padStart(2, '0');
                                        const period = hours >= 12 ? 'pm' : 'am';

                                        dateStr = `${year}-${month}-${day} ${hours}:${minutes}${period}`;
                                    }
                                } catch (e) {
                                    console.error('Error formatting announcement date:', e);
                                }
                            }

                            html += `
                            <div class="alert alert-info ${urgentClass} mb-2">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div class="flex-grow-1">
                                        <h6 class="alert-heading mb-1">${urgentIcon}${announcement.title}</h6>
                                        <p class="mb-1">${announcement.content}</p>
                                        <small class="text-muted">
                                            <i class="fas fa-book"></i> ${announcement.courseName || announcement.courseId || 'General'} | 
                                            <i class="fas fa-calendar"></i> ${dateStr}
                                            ${announcement.teacherName ? ` | <i class="fas fa-user"></i> ${announcement.teacherName}` : ''}
                                        </small>
                                    </div>
                                </div>
                            </div>
                        `;
                        });

                        container.innerHTML = html;
                    } else {
                        throw new Error(result.message || 'Failed to load notifications');
                    }
                } catch (error) {
                    console.error('❌ Error loading student notifications:', error);
                    console.error('❌ Error details:', {
                        message: error.message,
                        stack: error.stack,
                        name: error.name
                    });
                    container.innerHTML = '<p class="text-danger"><i class="fas fa-exclamation-circle"></i> Failed to load notifications. Check console for details.</p>';
                }
            }

            function viewCourseDetails(courseCode) {
                alert(`Course Details for ${courseCode} will be implemented in a future update.`);
            }

            function showError(message) {
                const errorDiv = document.createElement('div');
                errorDiv.className = 'alert alert-danger alert-dismissible fade show position-fixed';
                errorDiv.style.cssText = 'top: 20px; right: 20px; z-index: 9999; min-width: 300px;';
                errorDiv.innerHTML = `
                ${message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            `;
                document.body.appendChild(errorDiv);

                setTimeout(() => {
                    if (errorDiv.parentNode) {
                        errorDiv.parentNode.removeChild(errorDiv);
                    }
                }, 5000);
            }

            async function openStudentActionCenter() {
                console.log('🎯 Opening Student Action Center...');
                try {
                    // Show loading indicator
                    const loadingHTML = `
                    <div class="modal fade show" id="loadingModal" tabindex="-1" style="display: block; background: rgba(0,0,0,0.5);">
                        <div class="modal-dialog modal-sm modal-dialog-centered">
                            <div class="modal-content">
                                <div class="modal-body text-center p-4">
                                    <div class="spinner-border text-primary mb-3" role="status"></div>
                                    <p class="mb-0">Loading Action Center...</p>
                                </div>
                            </div>
                        </div>
                    </div>
                `;
                    document.body.insertAdjacentHTML('beforeend', loadingHTML);

                    console.log('📡 Fetching data from APIs...');
                    // Load data for the action center
                    const [dashboardResponse, enrolledResponse, availableResponse] = await Promise.all([
                        fetch('/api/student/dashboard-stats', { credentials: 'same-origin' }),
                        fetch('/api/student/enrolled-courses', { credentials: 'same-origin' }),
                        fetch('/api/student/available-courses', { credentials: 'same-origin' })
                    ]);

                    console.log('📊 Processing API responses...');
                    console.log('Dashboard response:', dashboardResponse.status);
                    console.log('Enrolled response:', enrolledResponse.status);
                    console.log('Available response:', availableResponse.status);

                    const dashboardData = dashboardResponse.ok ? await dashboardResponse.json() : { success: false };
                    const enrolledData = enrolledResponse.ok ? await enrolledResponse.json() : { success: false };
                    const availableData = availableResponse.ok ? await availableResponse.json() : { success: false };

                    // Remove loading modal
                    const loadingModal = document.getElementById('loadingModal');
                    if (loadingModal) loadingModal.remove();

                    const stats = dashboardData.success ? dashboardData.stats : {};
                    const enrolledCourses = enrolledData.success ? enrolledData.courses : [];
                    const availableCourses = availableData.success ? availableData.courses : [];

                    console.log('📊 Stats:', stats);
                    console.log('📚 Enrolled courses:', enrolledCourses.length);
                    console.log('📚 Available courses:', availableCourses.length);

                    const modalHTML = `
                    <div class="modal fade" id="studentActionModal" tabindex="-1">
                        <div class="modal-dialog modal-lg modal-dialog-centered">
                            <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                                <div class="modal-header bg-light dark-mode-header" style="border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                    <h5 class="modal-title fw-bold text-dark dark-mode-text mb-0">
                                        <i class="fas fa-graduation-cap me-2" style="color: #2196F3;"></i>
                                        Student Action Center
                                    </h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <div class="modal-body p-4 bg-light dark-mode-body">
                                    <!-- Quick Stats Cards -->
                                    <div class="row g-3 mb-4">
                                        <div class="col-4">
                                            <div class="card border-0 text-center dark-mode-card" style="border-radius: 12px; padding: 16px;">
                                                <div class="rounded-circle mx-auto mb-2 dark-mode-icon-bg-blue" style="width: 48px; height: 48px; display: flex; align-items: center; justify-content: center;">
                                                    <i class="fas fa-book-open" style="color: #2196F3; font-size: 20px;"></i>
                                                </div>
                                                <h4 class="mb-1" style="color: #2196F3; font-weight: 700;">${stats.enrolledCoursesCount || 0}</h4>
                                                <small class="text-muted fw-medium dark-mode-text-muted">Enrolled</small>
                                                <small class="d-block text-muted dark-mode-text-muted">Active Courses</small>
                                            </div>
                                        </div>
                                        <div class="col-4">
                                            <div class="card border-0 text-center dark-mode-card" style="border-radius: 12px; padding: 16px;">
                                                <div class="rounded-circle mx-auto mb-2 dark-mode-icon-bg-green" style="width: 48px; height: 48px; display: flex; align-items: center; justify-content: center;">
                                                    <i class="fas fa-certificate" style="color: #4CAF50; font-size: 20px;"></i>
                                                </div>
                                                <h4 class="mb-1" style="color: #4CAF50; font-weight: 700;">${stats.totalCredits || 0}</h4>
                                                <small class="text-muted fw-medium dark-mode-text-muted">Credits</small>
                                                <small class="d-block text-muted dark-mode-text-muted">Total Credits</small>
                                            </div>
                                        </div>
                                        <div class="col-4">
                                            <div class="card border-0 text-center dark-mode-card" style="border-radius: 12px; padding: 16px;">
                                                <div class="rounded-circle mx-auto mb-2 dark-mode-icon-bg-orange" style="width: 48px; height: 48px; display: flex; align-items: center; justify-content: center;">
                                                    <i class="fas fa-plus-circle" style="color: #FF9800; font-size: 20px;"></i>
                                                </div>
                                                <h4 class="mb-1" style="color: #FF9800; font-weight: 700;">${availableCourses.length}</h4>
                                                <small class="text-muted fw-medium dark-mode-text-muted">Available</small>
                                                <small class="d-block text-muted dark-mode-text-muted">New Courses</small>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <!-- Action Cards -->
                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <div class="card border-0 dark-mode-card" style="border-radius: 12px; transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'" onmouseout="this.style.transform='translateY(0)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3 dark-mode-icon-bg-blue" style="width: 56px; height: 56px; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-search" style="color: #2196F3; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark dark-mode-text">Browse & Enroll</h6>
                                                            <small class="text-muted dark-mode-text-muted">Find new courses</small>
                                                        </div>
                                                    </div>
                                                    <p class="text-muted mb-3 small dark-mode-text-muted">Browse ${availableCourses.length} available course${availableCourses.length !== 1 ? 's' : ''} and enroll in new subjects.</p>
                                                    <button class="btn w-100 fw-medium" onclick="handleBrowseCourses()" 
                                                        ${availableCourses.length === 0 ? 'disabled' : ''}
                                                        style="background: #2196F3; color: white; border: none; border-radius: 8px; padding: 10px;">
                                                        <i class="fas fa-search me-2"></i>Browse Courses (${availableCourses.length})
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card border-0 dark-mode-card" style="border-radius: 12px; transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'" onmouseout="this.style.transform='translateY(0)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3 dark-mode-icon-bg-red" style="width: 56px; height: 56px; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-times" style="color: #F44336; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark dark-mode-text">Drop Courses</h6>
                                                            <small class="text-muted dark-mode-text-muted">Manage enrollment</small>
                                                        </div>
                                                    </div>
                                                    <p class="text-muted mb-3 small dark-mode-text-muted">Drop from ${enrolledCourses.length} enrolled course${enrolledCourses.length !== 1 ? 's' : ''} if needed.</p>
                                                    <button class="btn w-100 fw-medium" onclick="handleDropCourse()" 
                                                        ${enrolledCourses.length === 0 ? 'disabled' : ''}
                                                        style="background: #F44336; color: white; border: none; border-radius: 8px; padding: 10px;">
                                                        <i class="fas fa-times me-2"></i>Drop Course (${enrolledCourses.length})
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card border-0 dark-mode-card" style="border-radius: 12px; transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'" onmouseout="this.style.transform='translateY(0)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3 dark-mode-icon-bg-purple" style="width: 56px; height: 56px; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-tasks" style="color: #9C27B0; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark dark-mode-text">View Assignments</h6>
                                                            <small class="text-muted dark-mode-text-muted">Track deadlines</small>
                                                        </div>
                                                    </div>
                                                    <p class="text-muted mb-3 small dark-mode-text-muted">Check assignments and upcoming deadlines for all courses.</p>
                                                    <button class="btn w-100 fw-medium" onclick="handleViewAssignments()" 
                                                        ${enrolledCourses.length === 0 ? 'disabled' : ''}
                                                        style="background: #9C27B0; color: white; border: none; border-radius: 8px; padding: 10px;">
                                                        <i class="fas fa-tasks me-2"></i>View Assignments
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card border-0 dark-mode-card" style="border-radius: 12px; transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'" onmouseout="this.style.transform='translateY(0)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3 dark-mode-icon-bg-green" style="width: 56px; height: 56px; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-chart-line" style="color: #4CAF50; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark dark-mode-text">View Grades</h6>
                                                            <small class="text-muted dark-mode-text-muted">Check progress</small>
                                                        </div>
                                                    </div>
                                                    <p class="text-muted mb-3 small dark-mode-text-muted">Review your grades and academic performance across all courses.</p>
                                                    <button class="btn w-100 fw-medium" onclick="handleViewGrades()" 
                                                        ${enrolledCourses.length === 0 ? 'disabled' : ''}
                                                        style="background: #4CAF50; color: white; border: none; border-radius: 8px; padding: 10px;">
                                                        <i class="fas fa-chart-line me-2"></i>View Grades
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08); transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'; this.style.boxShadow='0 8px 24px rgba(0,0,0,0.12)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 2px 8px rgba(0,0,0,0.08)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3" style="width: 56px; height: 56px; background: #FFF3E0; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-clock" style="color: #FF9800; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark">Class Schedules</h6>
                                                            <small class="text-muted">View class times</small>
                                                        </div>
                                                    </div>
                                                    <p class="text-muted mb-3 small">View class schedules for all your courses and plan attendance.</p>
                                                    <button class="btn w-100 fw-medium" onclick="handleViewClassSchedules()" 
                                                        ${enrolledCourses.length === 0 ? 'disabled' : ''}
                                                        style="background: #FF9800; color: white; border: none; border-radius: 8px; padding: 10px;">
                                                        <i class="fas fa-clock me-2"></i>View Class Schedules
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">
                                        Close
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                `;

                    // Remove existing modal if present
                    const existingModal = document.getElementById('studentActionModal');
                    if (existingModal) {
                        existingModal.remove();
                    }

                    // Add modal to body
                    document.body.insertAdjacentHTML('beforeend', modalHTML);

                    // Show modal
                    console.log('🎨 Creating and showing modal...');
                    const modalElement = document.getElementById('studentActionModal');
                    if (!modalElement) {
                        console.error('❌ Modal element not found!');
                        throw new Error('Modal element not created properly');
                    }

                    const modal = new bootstrap.Modal(modalElement);
                    modal.show();
                    console.log('✅ Student Action Center modal shown successfully!');

                } catch (error) {
                    console.error('❌ Error loading action center:', error);

                    // Remove loading modal if it exists
                    const loadingModal = document.getElementById('loadingModal');
                    if (loadingModal) loadingModal.remove();

                    // Show error message
                    showErrorMessage('Failed to load Student Action Center. Please try again.');
                }
            }

            function closeStudentActionModal() {
                console.log('📞 Closing Student Action Center modal...');
                try {
                    const modalElement = document.getElementById('studentActionModal');
                    if (modalElement) {
                        const modal = bootstrap.Modal.getInstance(modalElement);
                        if (modal) {
                            modal.hide();
                            console.log('✅ Modal closed successfully');
                        } else {
                            console.log('ℹ️ No modal instance found, removing element directly');
                            modalElement.remove();
                        }
                    } else {
                        console.log('ℹ️ Modal element not found');
                    }
                } catch (error) {
                    console.error('❌ Error closing modal:', error);
                }
            }

            // Handler functions for Student Action Center buttons
            async function handleBrowseCourses() {
                console.log('🔎 Handle Browse Courses clicked');
                closeStudentActionModal();
                await new Promise(resolve => setTimeout(resolve, 300)); // Wait for modal to close
                showAvailableCourses();
            }

            async function handleDropCourse() {
                console.log('🖾 Handle Drop Course clicked');
                closeStudentActionModal();
                await new Promise(resolve => setTimeout(resolve, 300)); // Wait for modal to close
                dropCourse();
            }

            async function handleViewAssignments() {
                console.log('📝 Handle View Assignments clicked');
                closeStudentActionModal();
                await new Promise(resolve => setTimeout(resolve, 300)); // Wait for modal to close

                try {
                    // Try to fetch assignments from enrolled courses
                    const response = await fetch('/api/student/assignments');
                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            showAssignmentsModal(result.assignments);
                            return;
                        }
                    }

                    // If no assignments found, show empty list
                    showAssignmentsModal([]);

                } catch (error) {
                    console.error('Error fetching assignments:', error);
                    // Show empty list on error
                    showAssignmentsModal([]);
                }
            }

            async function handleViewGrades() {
                console.log('📊 Handle View Grades clicked');
                closeStudentActionModal();
                await new Promise(resolve => setTimeout(resolve, 300)); // Wait for modal to close

                try {
                    // Try to fetch grades from enrolled courses
                    const response = await fetch('/api/student/grades');
                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            showGradesModal(result.grades);
                            return;
                        }
                    }

                    // If no grades found, show empty list
                    showGradesModal([]);

                } catch (error) {
                    console.error('Error fetching grades:', error);
                    // Show empty list on error
                    showGradesModal([]);
                }
            }

            async function handleViewClassSchedules() {
                console.log('🕒 Handle View Class Schedules clicked');
                closeStudentActionModal();
                await new Promise(resolve => setTimeout(resolve, 300)); // Wait for modal to close

                try {
                    // Try to fetch class schedules from enrolled courses
                    const response = await fetch('/api/student/office-hours'); // Keep same endpoint for now
                    if (response.ok) {
                        const result = await response.json();
                        if (result.success && result.officeHours && result.officeHours.length > 0) {
                            showClassSchedulesModal(result.officeHours);
                            return;
                        }
                    }
                } catch (error) {
                    console.error('Error fetching class schedules:', error);
                }

                // Show empty list if no real data found
                showClassSchedulesModal([]);
            }

            // Legacy alias
            async function handleViewOfficeHours() {
                handleViewClassSchedules();
            }

            function showAssignmentsModal(assignments) {
                let assignmentsHTML = '';

                if (!assignments || assignments.length === 0) {
                    assignmentsHTML = `
                    <div class="text-center py-5">
                        <i class="fas fa-clipboard-list fa-3x text-muted mb-3"></i>
                        <h5 class="text-muted">No Assignments Found</h5>
                        <p class="text-muted">You don't have any assignments at the moment.</p>
                    </div>
                `;
                } else {
                    assignments.forEach(assignment => {
                        const dueDate = new Date(assignment.dueDate);
                        const isOverdue = dueDate < new Date();
                        const statusClass = isOverdue ? 'text-danger' : 'text-success';
                        const statusIcon = isOverdue ? 'fa-exclamation-triangle' : 'fa-clock';
                        const statusText = isOverdue ? 'Overdue' : 'Pending';

                        assignmentsHTML += `
                        <div class="card mb-3 border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                            <div class="card-body p-4">
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <div class="d-flex align-items-center">
                                        <div class="rounded-circle me-3" style="width: 40px; height: 40px; background: #F3E5F5; display: flex; align-items: center; justify-content: center;">
                                            <i class="fas fa-file-alt" style="color: #9C27B0; font-size: 16px;"></i>
                                        </div>
                                        <div>
                                            <h6 class="mb-0 fw-bold text-dark">${assignment.title}</h6>
                                            <small class="text-muted">${assignment.courseCode}</small>
                                        </div>
                                    </div>
                                    <span class="badge ${isOverdue ? 'bg-danger' : 'bg-primary'}">
                                        <i class="fas ${statusIcon} me-1"></i>${statusText}
                                    </span>
                                </div>
                                <p class="text-muted mb-3 small">${assignment.description}</p>
                                <div class="d-flex justify-content-between align-items-center">
                                    <small class="text-muted">
                                        <i class="fas fa-calendar me-1"></i>
                                        Due: ${dueDate.toLocaleDateString()}
                                    </small>
                                    <small class="${isOverdue ? 'text-danger' : 'text-success'} fw-medium">
                                        ${isOverdue ? 'Overdue' : 'On Track'}
                                    </small>
                                </div>
                            </div>
                        </div>
                    `;
                    });
                }

                const modalHTML = `
                <div class="modal fade" id="assignmentsModal" tabindex="-1">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header" style="background: #fff; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-dark mb-0">
                                    <i class="fas fa-tasks me-2" style="color: #9C27B0;"></i>My Assignments
                                </h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4" style="background: #f8f9fa; max-height: 500px; overflow-y: auto;">
                                ${assignmentsHTML}
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Close</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('assignmentsModal');
                if (existingModal) existingModal.remove();

                // Add and show modal
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('assignmentsModal'));
                modal.show();
            }

            function showGradesModal(grades) {
                let gradesHTML = '';

                if (!grades || grades.length === 0) {
                    gradesHTML = `
                    <div class="text-center py-5">
                        <i class="fas fa-chart-line fa-3x text-muted mb-3"></i>
                        <h5 class="text-muted">No Grades Available</h5>
                        <p class="text-muted">Your grades haven't been posted yet.</p>
                    </div>
                `;
                } else {
                    grades.forEach(grade => {
                        // Support letter grades like A, A-, B+ etc., or numeric if provided
                        const raw = (grade.grade || '').toString().trim();
                        const isNumeric = /^\d+(\.\d+)?$/.test(raw);
                        const letter = isNumeric ? convertPercentageToLetter(parseFloat(raw)) : raw;

                        // Color/icon by letter
                        let gradeClass = 'text-success';
                        let gradeIcon = 'fa-check-circle';
                        const rank = letterRank(letter);
                        if (rank <= 1.5) { // C range or lower
                            gradeClass = 'text-warning';
                            gradeIcon = 'fa-exclamation-circle';
                        }
                        if (rank <= 0.5) { // D/F
                            gradeClass = 'text-danger';
                            gradeIcon = 'fa-times-circle';
                        }

                        gradesHTML += `
                        <div class="card mb-3 border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                            <div class="card-body p-4">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div class="d-flex align-items-center">
                                        <div class="rounded-circle me-3" style="width: 48px; height: 48px; background: #E8F5E8; display: flex; align-items: center; justify-content: center;">
                                            <i class="fas fa-graduation-cap" style="color: #4CAF50; font-size: 18px;"></i>
                                        </div>
                                        <div>
                                            <h6 class="mb-1 fw-bold text-dark">${grade.courseCode}</h6>
                                            <p class="mb-1 text-muted small">${grade.courseName}</p>
                                            <small class="text-muted">
                                                <i class="fas fa-user-tie me-1"></i>
                                                ${grade.teacherName} • ${grade.credits} Credits
                                            </small>
                                        </div>
                                    </div>
                                    <div class="text-end">
                                        <div class="rounded-pill px-3 py-2" style="background: ${rank >= 2 ? '#E8F5E8' : rank >= 1 ? '#FFF3E0' : '#FFEBEE'}; display: inline-block;">
                                            <h5 class="mb-0 ${gradeClass} fw-bold">
                                                ${letter}
                                            </h5>
                                        </div>
                                        <div class="mt-1">
                                            <small class="${gradeClass} fw-medium">
                                                <i class="fas ${gradeIcon} me-1"></i>
                                                ${rank >= 2 ? 'Excellent' : rank >= 1 ? 'Good' : 'Needs Improvement'}
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    `;
                    });
                }

                // Helper: convert numeric percentage to letter (fallback only)
                function convertPercentageToLetter(p) {
                    if (isNaN(p)) return 'N/A';
                    if (p >= 90) return 'A';
                    if (p >= 85) return 'A-';
                    if (p >= 80) return 'B+';
                    if (p >= 75) return 'B';
                    if (p >= 70) return 'B-';
                    if (p >= 65) return 'C+';
                    if (p >= 60) return 'C';
                    if (p >= 55) return 'C-';
                    if (p >= 50) return 'D';
                    return 'F';
                }

                // Helper: rank letters to pick color bands (F=0 … A=2)
                function letterRank(letter) {
                    const order = ['F', 'D', 'C-', 'C', 'C+', 'B-', 'B', 'B+', 'A-', 'A'];
                    const idx = order.indexOf((letter || '').toUpperCase());
                    if (idx < 0) return 1; // neutral
                    return idx / (order.length - 1) * 2; // 0..2
                }

                const modalHTML = `
                <div class="modal fade" id="gradesModal" tabindex="-1">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header" style="background: #fff; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-dark mb-0">
                                    <i class="fas fa-chart-line me-2" style="color: #4CAF50;"></i>My Grades
                                </h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4" style="background: #f8f9fa; max-height: 500px; overflow-y: auto;">
                                ${gradesHTML}
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Close</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('gradesModal');
                if (existingModal) existingModal.remove();

                // Add and show modal
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('gradesModal'));
                modal.show();
            }

            function showClassSchedulesModal(classSchedules) {
                let schedulesHTML = '';

                if (!classSchedules || classSchedules.length === 0) {
                    schedulesHTML = `
                    <div class="text-center py-5">
                        <i class="fas fa-clock fa-3x text-muted mb-3"></i>
                        <h5 class="text-muted">No Class Schedules Available</h5>
                        <p class="text-muted">Your teachers haven't posted class schedules yet.</p>
                    </div>
                `;
                } else {
                    // Group class schedules by teacher
                    const groupedByTeacher = classSchedules.reduce((acc, schedule) => {
                        const teacherKey = schedule.teacherName;
                        if (!acc[teacherKey]) {
                            acc[teacherKey] = [];
                        }
                        acc[teacherKey].push(schedule);
                        return acc;
                    }, {});

                    Object.entries(groupedByTeacher).forEach(([teacherName, teacherSchedules]) => {
                        schedulesHTML += `
                        <div class="card mb-3 border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                            <div class="card-body p-4">
                                <div class="d-flex align-items-center mb-3">
                                    <div class="rounded-circle me-3" style="width: 48px; height: 48px; background: #FFF3E0; display: flex; align-items: center; justify-content: center;">
                                        <i class="fas fa-user-tie" style="color: #FF9800; font-size: 18px;"></i>
                                    </div>
                                    <div>
                                        <h6 class="mb-1 fw-bold text-dark">${teacherName}</h6>
                                        <small class="text-muted">Available for consultation</small>
                                    </div>
                                </div>
                                <div class="row">
                    `;

                        teacherSchedules.forEach(schedule => {
                            const startTime = schedule.startTime.substring(0, 5); // Remove seconds
                            const endTime = schedule.endTime.substring(0, 5);

                            schedulesHTML += `
                            <div class="col-md-6 mb-3">
                                <div class="p-3" style="background: #f8f9fa; border-radius: 8px; border-left: 4px solid #FF9800;">
                                    <div class="d-flex justify-content-between align-items-start mb-2">
                                        <strong class="text-dark">${schedule.day}</strong>
                                        <span class="badge bg-primary">${schedule.courseCode}</span>
                                    </div>
                                    <div class="mb-2">
                                        <i class="fas fa-clock me-2 text-muted"></i>
                                        <span class="text-dark">${startTime} - ${endTime}</span>
                                    </div>
                                    <div class="mb-1">
                                        <i class="fas fa-map-marker-alt me-2 text-muted"></i>
                                        <span class="text-dark">${schedule.location}</span>
                                    </div>
                                    <div>
                                        <small class="text-muted">${schedule.courseName}</small>
                                    </div>
                                </div>
                            </div>
                        `;
                        });

                        schedulesHTML += `
                                </div>
                            </div>
                        </div>
                    `;
                    });
                }

                const modalHTML = `
                <div class="modal fade" id="officeHoursModal" tabindex="-1">
                    <div class="modal-dialog modal-xl modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header" style="background: #fff; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-dark mb-0">
                                    <i class="fas fa-clock me-2" style="color: #FF9800;"></i>Teacher Office Hours
                                </h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4" style="background: #f8f9fa; max-height: 500px; overflow-y: auto;">
                                ${schedulesHTML}
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Close</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('officeHoursModal');
                if (existingModal) existingModal.remove();

                // Add and show modal
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('officeHoursModal'));
                modal.show();
            }

            function toggleDarkMode() {
                const body = document.body;
                const isDarkMode = body.classList.contains('dark-mode');

                if (isDarkMode) {
                    body.classList.remove('dark-mode');
                    body.classList.add('light-mode');
                } else {
                    body.classList.add('dark-mode');
                    body.classList.remove('light-mode');
                }

                // Save preference as simple flag
                localStorage.setItem('darkMode', String(!isDarkMode));
            }

            function viewCourseDetailsModal(courseCode, courseName, teacherName, credits, description) {
                const modalHTML = `
                <div class="modal fade" id="courseDetailsModal" tabindex="-1">
                    <div class="modal-dialog modal-lg">
                        <div class="modal-content">
                            <div class="modal-header bg-gradient text-white" style="background: linear-gradient(135deg, #007bff, #6610f2) !important;">
                                <h5 class="modal-title">
                                    <i class="fas fa-book-open"></i> Course Details
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="row">
                                    <div class="col-md-8">
                                        <div class="card border-0 h-100">
                                            <div class="card-body">
                                                <div class="d-flex justify-content-between align-items-start mb-3">
                                                    <div>
                                                        <h4 class="text-primary mb-1">${courseCode}</h4>
                                                        <h6 class="text-muted mb-0">${courseName}</h6>
                                                    </div>
                                                    <span class="badge bg-info fs-6">${credits} Credits</span>
                                                </div>
                                                
                                                <div class="mb-3">
                                                    <h6 class="text-secondary mb-2">
                                                        <i class="fas fa-user-tie"></i> Instructor
                                                    </h6>
                                                    <p class="mb-0">${teacherName}</p>
                                                </div>
                                                
                                                <div class="mb-3">
                                                    <h6 class="text-secondary mb-2">
                                                        <i class="fas fa-align-left"></i> Description
                                                    </h6>
                                                    <p class="mb-0">${description}</p>
                                                </div>
                                                
                                                <div class="row">
                                                    <div class="col-6">
                                                        <div class="text-center p-3 bg-light rounded">
                                                            <i class="fas fa-calendar-alt text-primary mb-2"></i>
                                                            <h6 class="mb-1">Enrolled</h6>
                                                            <small class="text-muted">Currently Active</small>
                                                        </div>
                                                    </div>
                                                    <div class="col-6">
                                                        <div class="text-center p-3 bg-light rounded">
                                                            <i class="fas fa-chart-line text-success mb-2"></i>
                                                            <h6 class="mb-1">Progress</h6>
                                                            <small class="text-muted">In Progress</small>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-4">
                                        <div class="card border-0 h-100 bg-light">
                                            <div class="card-body">
                                                <h6 class="card-title text-center mb-3">
                                                    <i class="fas fa-tools"></i> Quick Actions
                                                </h6>
                                                
                                                <div class="d-grid gap-2">
                                                    <button class="btn btn-danger" onclick="dropSpecificCourse('${courseCode}', '${courseName}'); bootstrap.Modal.getInstance(document.getElementById('courseDetailsModal')).hide();">
                                                        <i class="fas fa-trash"></i> Drop Course
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times"></i> Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('courseDetailsModal');
                if (existingModal) {
                    existingModal.remove();
                }

                // Add modal to body
                document.body.insertAdjacentHTML('beforeend', modalHTML);

                // Show modal
                const modal = new bootstrap.Modal(document.getElementById('courseDetailsModal'));
                modal.show();
            }

            async function dropSpecificCourse(courseCode, courseName) {
                try {
                    const response = await fetch('/api/student/drop', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: new URLSearchParams({
                            courseCode: courseCode
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Refresh dashboard data silently
                        await loadStudentData();
                    } else {
                        showErrorMessage(result.message || 'Failed to drop course');
                    }
                } catch (error) {
                    console.error('Error dropping course:', error);
                    showErrorMessage('Failed to drop course. Please try again.');
                }
            }

            function showSuccessMessage(message) {
                const alertHTML = `
                <div class="alert alert-success alert-dismissible fade show position-fixed" style="top: 20px; right: 20px; z-index: 9999; min-width: 300px;">
                    <i class="fas fa-check-circle"></i> ${message}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            `;
                document.body.insertAdjacentHTML('beforeend', alertHTML);

                // Auto remove after 5 seconds
                setTimeout(() => {
                    const alert = document.querySelector('.alert-success');
                    if (alert) alert.remove();
                }, 5000);
            }

            function showErrorMessage(message) {
                const alertHTML = `
                <div class="alert alert-danger alert-dismissible fade show position-fixed" style="top: 20px; right: 20px; z-index: 9999; min-width: 300px;">
                    <i class="fas fa-exclamation-triangle"></i> ${message}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            `;
                document.body.insertAdjacentHTML('beforeend', alertHTML);

                // Auto remove after 5 seconds
                setTimeout(() => {
                    const alert = document.querySelector('.alert-danger');
                    if (alert) alert.remove();
                }, 5000);
            }

            async function dropCourse() {
                try {
                    // Get enrolled courses from database
                    const response = await fetch('/api/student/enrolled-courses');
                    if (!response.ok) {
                        throw new Error('Failed to fetch enrolled courses');
                    }

                    const result = await response.json();
                    if (!result.success) {
                        throw new Error(result.message || 'Failed to load enrolled courses');
                    }

                    const enrolledCourses = result.courses;

                    if (enrolledCourses.length === 0) {
                        alert('You are not enrolled in any courses yet.');
                        return;
                    }

                    showDropCourseModal(enrolledCourses);
                } catch (error) {
                    console.error('Error loading enrolled courses for dropping:', error);
                    alert('Failed to load enrolled courses. Please try again.');
                }
            }

            function showDropCourseModal(enrolledCourses) {

                // Create a form dialog
                const formHTML = `
                <div class="modal" id="dropCourseModal" tabindex="-1" style="display: block; background-color: rgba(0,0,0,0.5);">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content">
                            <div class="modal-header">
                                <h5 class="modal-title">Drop Course</h5>
                                <button type="button" class="btn-close" onclick="closeDropCourseModal()"></button>
                            </div>
                            <div class="modal-body">
                                <form id="dropCourseForm">
                                    <div class="mb-3">
                                        <label for="courseSelect" class="form-label">Select Course to Drop</label>
                                        <select class="form-select" id="courseSelect" required>
                                            <option value="" selected disabled>Choose a course...</option>
                                            ${enrolledCourses.map(course => `
                                                <option value="${course.courseCode}">${course.courseCode} - ${course.courseName}</option>
                                            `).join('')}
                                        </select>
                                    </div>
                                    <div class="mb-3">
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" id="confirmDrop" required>
                                            <label class="form-check-label" for="confirmDrop">
                                                I understand that dropping this course may affect my academic progress and cannot be undone.
                                            </label>
                                        </div>
                                    </div>
                                </form>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" onclick="closeDropCourseModal()">Cancel</button>
                                <button type="button" class="btn btn-danger" onclick="submitDropCourseForm()">Drop Course</button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Add the form to the body
                const formContainer = document.createElement('div');
                formContainer.id = 'dropCourseModalContainer';
                formContainer.innerHTML = formHTML;
                document.body.appendChild(formContainer);
            }

            function closeDropCourseModal() {
                const formContainer = document.getElementById('dropCourseModalContainer');
                if (formContainer) {
                    document.body.removeChild(formContainer);
                }
            }

            // Profile Management Functions
            async function openProfileModal() {
                console.log('🔍 Opening Profile Modal...');
                try {
                    // Fetch current user profile data
                    const response = await fetch('/api/student/profile', { credentials: 'same-origin' });
                    if (!response.ok) {
                        throw new Error('Failed to fetch profile data');
                    }

                    const result = await response.json();
                    if (result.success) {
                        const user = result.user;
                        showProfileModal(user);
                    } else {
                        showErrorMessage(result.message || 'Failed to load profile');
                    }
                } catch (error) {
                    console.error('Error loading profile:', error);
                    showErrorMessage('Failed to load profile. Please try again.');
                }
            }

            function showProfileModal(user) {
                const modalHTML = `
                <div class="modal fade" id="profileModal" tabindex="-1">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header bg-gradient text-white" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold mb-0">
                                    <i class="fas fa-user me-2"></i>My Profile
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4">
                                <!-- Profile Picture Section -->
                                <div class="text-center mb-4">
                                    <div class="position-relative d-inline-block">
                                        <img id="profilePicture" src="${user.profilePicture || 'data:image/svg+xml;base64,' + btoa('<svg width="150" height="150" xmlns="http://www.w3.org/2000/svg"><circle cx="75" cy="75" r="75" fill="#667eea"/><text x="75" y="85" font-family="Arial" font-size="60" fill="white" text-anchor="middle">' + (user.fullName ? user.fullName.charAt(0).toUpperCase() : 'U') + '</text></svg>')}"
                                                 class="rounded-circle border" style="width: 120px; height: 120px; object-fit: cover;" alt="Profile Picture">
                                        <button class="btn btn-sm btn-primary position-absolute bottom-0 end-0 rounded-circle"
                                                onclick="openProfilePictureModal()" style="width: 32px; height: 32px; padding: 0;">
                                            <i class="fas fa-camera"></i>
                                        </button>
                                    </div>
                                    <h4 class="mt-3 mb-1">${user.fullName || 'N/A'}</h4>
                                    <p class="text-muted mb-0">${user.username}</p>
                                </div>

                                <!-- Profile Information -->
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Full Name</label>
                                            <p class="mb-0" id="displayFullName">${user.fullName || 'Not set'}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Username</label>
                                            <p class="mb-0" id="displayUsername">${user.username}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Email</label>
                                            <p class="mb-0" id="displayEmail">${user.email || 'Not set'}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Phone</label>
                                            <p class="mb-0" id="displayPhone">${user.phone || 'Not set'}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Department</label>
                                            <p class="mb-0" id="displayDepartment">${user.department || 'Not set'}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Role</label>
                                            <p class="mb-0" id="displayRole">${user.role ? user.role.charAt(0).toUpperCase() + user.role.slice(1) : 'Student'}</p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Status</label>
                                            <p class="mb-0" id="displayStatus">
                                                <span class="badge bg-${user.status === 'approved' ? 'success' : user.status === 'pending' ? 'warning' : 'danger'}">
                                                    ${user.status ? user.status.charAt(0).toUpperCase() + user.status.slice(1) : 'Active'}
                                                </span>
                                            </p>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="form-group">
                                            <label class="form-label fw-bold text-muted">Registration Date</label>
                                            <p class="mb-0" id="displayRegistrationDate">${user.registrationDate ? new Date(user.registrationDate).toLocaleDateString() : 'N/A'}</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer" style="background: #f8f9fa; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-primary" onclick="openEditProfileModal()">
                                    <i class="fas fa-edit me-2"></i>Edit Profile
                                </button>
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-2"></i>Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('profileModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('profileModal'));
                modal.show();
            }

            function openEditProfileModal() {
                // Close current profile modal
                const profileModal = bootstrap.Modal.getInstance(document.getElementById('profileModal'));
                if (profileModal) profileModal.hide();

                // Get current values
                const fullName = document.getElementById('displayFullName').textContent === 'Not set' ? '' : document.getElementById('displayFullName').textContent;
                const email = document.getElementById('displayEmail').textContent === 'Not set' ? '' : document.getElementById('displayEmail').textContent;
                const phone = document.getElementById('displayPhone').textContent === 'Not set' ? '' : document.getElementById('displayPhone').textContent;
                const department = document.getElementById('displayDepartment').textContent === 'Not set' ? '' : document.getElementById('displayDepartment').textContent;

                const modalHTML = `
                <div class="modal fade" id="editProfileModal" tabindex="-1">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header bg-gradient text-white" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold mb-0">
                                    <i class="fas fa-edit me-2"></i>Edit Profile
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4">
                                <form id="editProfileForm">
                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <label for="editFullName" class="form-label fw-bold">Full Name *</label>
                                            <input type="text" class="form-control" id="editFullName" value="${fullName}" required>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="editEmail" class="form-label fw-bold">Email *</label>
                                            <input type="email" class="form-control" id="editEmail" value="${email}" required>
                                        </div>
                                        <div class="col-md-6">
                                            <label for="editPhone" class="form-label fw-bold">Phone</label>
                                            <input type="tel" class="form-control" id="editPhone" value="${phone}">
                                        </div>
                                        <div class="col-md-6">
                                            <label for="editDepartment" class="form-label fw-bold">Department</label>
                                            <input type="text" class="form-control" id="editDepartment" value="${department}">
                                        </div>
                                    </div>
                                </form>
                            </div>
                            <div class="modal-footer" style="background: #f8f9fa; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-success" onclick="saveProfileChanges()">
                                    <i class="fas fa-save me-2"></i>Save Changes
                                </button>
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-2"></i>Cancel
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('editProfileModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('editProfileModal'));
                modal.show();
            }

            async function saveProfileChanges() {
                const fullName = document.getElementById('editFullName').value.trim();
                const email = document.getElementById('editEmail').value.trim();
                const phone = document.getElementById('editPhone').value.trim();
                const department = document.getElementById('editDepartment').value.trim();

                if (!fullName || !email) {
                    showErrorMessage('Full Name and Email are required.');
                    return;
                }

                try {
                    const response = await fetch('/api/student/profile', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        credentials: 'same-origin',
                        body: JSON.stringify({
                            fullName: fullName,
                            email: email,
                            phone: phone,
                            department: department
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Close edit modal
                        const editModal = bootstrap.Modal.getInstance(document.getElementById('editProfileModal'));
                        if (editModal) editModal.hide();

                        showSuccessMessage('Profile updated successfully!');
                        // Refresh profile modal
                        setTimeout(() => openProfileModal(), 500);
                    } else {
                        showErrorMessage(result.message || 'Failed to update profile');
                    }
                } catch (error) {
                    console.error('Error updating profile:', error);
                    showErrorMessage('Failed to update profile. Please try again.');
                }
            }

            function openChangePasswordModal() {
                const modalHTML = `
                <div class="modal fade" id="changePasswordModal" tabindex="-1">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header bg-gradient text-white" style="background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold mb-0">
                                    <i class="fas fa-key me-2"></i>Change Password
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4">
                                <form id="changePasswordForm">
                                    <div class="mb-3">
                                        <label for="currentPassword" class="form-label fw-bold">Current Password *</label>
                                        <input type="password" class="form-control" id="currentPassword" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="newPassword" class="form-label fw-bold">New Password *</label>
                                        <input type="password" class="form-control" id="newPassword" required minlength="6">
                                        <div class="form-text">Password must be at least 6 characters long.</div>
                                    </div>
                                    <div class="mb-3">
                                        <label for="confirmPassword" class="form-label fw-bold">Confirm New Password *</label>
                                        <input type="password" class="form-control" id="confirmPassword" required minlength="6">
                                    </div>
                                </form>
                            </div>
                            <div class="modal-footer" style="background: #f8f9fa; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-success" onclick="changePassword()">
                                    <i class="fas fa-save me-2"></i>Change Password
                                </button>
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-2"></i>Cancel
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('changePasswordModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('changePasswordModal'));
                modal.show();
            }

            async function changePassword() {
                const currentPassword = document.getElementById('currentPassword').value;
                const newPassword = document.getElementById('newPassword').value;
                const confirmPassword = document.getElementById('confirmPassword').value;

                if (!currentPassword || !newPassword || !confirmPassword) {
                    showErrorMessage('All password fields are required.');
                    return;
                }

                if (newPassword !== confirmPassword) {
                    showErrorMessage('New password and confirmation do not match.');
                    return;
                }

                if (newPassword.length < 6) {
                    showErrorMessage('New password must be at least 6 characters long.');
                    return;
                }

                try {
                    const response = await fetch('/api/student/change-password', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        credentials: 'same-origin',
                        body: JSON.stringify({
                            currentPassword: currentPassword,
                            newPassword: newPassword
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Close modal
                        const modal = bootstrap.Modal.getInstance(document.getElementById('changePasswordModal'));
                        if (modal) modal.hide();

                        showSuccessMessage('Password changed successfully!');
                        // Clear form
                        document.getElementById('changePasswordForm').reset();
                    } else {
                        showErrorMessage(result.message || 'Failed to change password');
                    }
                } catch (error) {
                    console.error('Error changing password:', error);
                    showErrorMessage('Failed to change password. Please try again.');
                }
            }

            function openProfilePictureModal() {
                const modalHTML = `
                <div class="modal fade" id="profilePictureModal" tabindex="-1">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                            <div class="modal-header bg-gradient text-white" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold mb-0">
                                    <i class="fas fa-camera me-2"></i>Change Profile Picture
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4">
                                <div class="mb-4">
                                    <h6 class="text-center mb-3">Choose Profile Picture</h6>
                                </div>

                                <!-- File Upload Section -->
                                <div class="mb-4">
                                    <div class="border border-2 border-dashed border-primary rounded p-4 text-center" style="cursor: pointer;" onclick="document.getElementById('profilePictureInput').click()">
                                        <i class="fas fa-cloud-upload-alt fa-2x text-primary mb-2"></i>
                                        <p class="mb-1">Click to upload from device</p>
                                        <small class="text-muted">PNG, JPG, GIF up to 5MB</small>
                                    </div>
                                    <input type="file" id="profilePictureInput" accept="image/*" style="display: none;" onchange="handleFileUpload(event)">
                                </div>

                                <div class="text-center mb-3">
                                    <small class="text-muted">or choose from placeholders</small>
                                </div>

                                <!-- Placeholder Images -->
                                <div class="row g-2">
                                    <div class="col-4">
                                        <img src="data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+PGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM2NjdlZWEiLz48dGV4dCB4PSI0MCIgeT0iNTAiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSI0MCIgZmlsbD0id2hpdGUiIHRleHQtYW5jaG9yPSJtaWRkbGUiPkE8L3RleHQ+PC9zdmc+" class="rounded-circle border cursor-pointer"
                                             onclick="selectPlaceholderPicture('A')" style="cursor: pointer;">
                                    </div>
                                    <div class="col-4">
                                        <img src="data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+PGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM3NjRiYTIiLz48dGV4dCB4PSI0MCIgeT0iNTAiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSI0MCIgZmlsbD0id2hpdGUiIHRleHQtYW5jaG9yPSJtaWRkbGUiPkI8L3RleHQ+PC9zdmc+" class="rounded-circle border cursor-pointer"
                                             onclick="selectPlaceholderPicture('B')" style="cursor: pointer;">
                                    </div>
                                    <div class="col-4">
                                        <img src="data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHhtbG5zPSJodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyI+PGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNlZTVhMjQiLz48dGV4dCB4PSI0MCIgeT0iNTAiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSI0MCIgZmlsbD0id2hpdGUiIHRleHQtYW5jaG9yPSJtaWRkbGUiPkM8L3RleHQ+PC9zdmc+" class="rounded-circle border cursor-pointer"
                                             onclick="selectPlaceholderPicture('C')" style="cursor: pointer;">
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer" style="background: #f8f9fa; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-2"></i>Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('profilePictureModal');
                if (existingModal) existingModal.remove();

                // Add modal to body and show
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('profilePictureModal'));
                modal.show();
            }

            async function selectPlaceholderPicture(letter) {
                const colors = { 'A': '667eea', 'B': '764ba2', 'C': 'ee5a24' };
                const newSrc = `data:image/svg+xml;base64,${btoa(`<svg width="150" height="150" xmlns="http://www.w3.org/2000/svg"><circle cx="75" cy="75" r="75" fill="#${colors[letter]}"/><text x="75" y="85" font-family="Arial" font-size="60" fill="white" text-anchor="middle">${letter}</text></svg>`)}`;

                try {
                    // Update profile picture on server
                    const response = await fetch('/api/student/upload-profile-picture', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        credentials: 'same-origin',
                        body: new URLSearchParams({
                            profilePictureUrl: newSrc
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Update profile picture in profile modal
                        const profilePic = document.getElementById('profilePicture');
                        if (profilePic) {
                            profilePic.src = newSrc;
                        }

                        // Update navbar profile picture
                        updateNavbarProfilePicture(newSrc);

                        // Close modal
                        const modal = bootstrap.Modal.getInstance(document.getElementById('profilePictureModal'));
                        if (modal) modal.hide();

                        showSuccessMessage('Profile picture updated successfully!');
                    } else {
                        showErrorMessage(result.message || 'Failed to update profile picture');
                    }
                } catch (error) {
                    console.error('Error updating profile picture:', error);
                    showErrorMessage('Failed to update profile picture. Please try again.');
                }
            }

            async function handleFileUpload(event) {
                const file = event.target.files[0];
                if (!file) return;

                console.log('File selected:', file.name, file.type, file.size);

                // Validate file type
                if (!file.type.startsWith('image/')) {
                    showErrorMessage('Please select a valid image file.');
                    return;
                }

                // Validate file size (2MB limit for maximum compatibility)
                const maxSizeKB = 2048; // 2MB
                if (file.size > maxSizeKB * 1024) {
                    showErrorMessage(`File size must be less than ${maxSizeKB/1024}MB. Your file is ${(file.size / (1024*1024)).toFixed(2)}MB.`);
                    return;
                }

                try {
                    // Show loading indicator
                    const uploadArea = event.target.parentElement;
                    const originalContent = uploadArea.innerHTML;
                    uploadArea.innerHTML = '<div class="text-center"><div class="spinner-border text-primary" role="status"></div><p class="mt-2">Uploading...</p></div>';

                    // Convert file to base64
                    const base64String = await fileToBase64(file);
                    const dataUrl = `data:${file.type};base64,${base64String}`;

                    console.log('Data URL length:', dataUrl.length);
                    console.log('Data URL starts with:', dataUrl.substring(0, 50));

                    // Upload to server
                    const formData = new FormData();
                    formData.append('imageData', dataUrl);
                    formData.append('fileName', file.name);
                    formData.append('fileType', file.type);

                    const response = await fetch('/api/student/upload-profile-picture-file', {
                        method: 'POST',
                        credentials: 'same-origin',
                        body: formData
                    });

                    console.log('Upload response status:', response.status);

                    const result = await response.json();
                    console.log('Upload result:', result);

                    if (result.success) {
                        // Update profile picture in profile modal
                        const profilePic = document.getElementById('profilePicture');
                        if (profilePic) {
                            profilePic.src = dataUrl;
                        }

                        // Update navbar profile picture
                        updateNavbarProfilePicture(dataUrl);

                        // Close modal
                        const modal = bootstrap.Modal.getInstance(document.getElementById('profilePictureModal'));
                        if (modal) modal.hide();

                        showSuccessMessage('Profile picture uploaded successfully!');
                    } else {
                        // Restore original content
                        uploadArea.innerHTML = originalContent;
                        showErrorMessage(result.message || 'Failed to upload profile picture');
                    }
                } catch (error) {
                    console.error('Error uploading file:', error);
                    // Restore original content
                    const uploadArea = event.target.parentElement;
                    uploadArea.innerHTML = originalContent;
                    showErrorMessage('Failed to upload profile picture. Please try again.');
                }
            }

            function fileToBase64(file) {
                return new Promise((resolve, reject) => {
                    const reader = new FileReader();
                    reader.readAsDataURL(file);
                    reader.onload = () => {
                        // Extract base64 string (remove data:image/...;base64, prefix)
                        const base64 = reader.result.split(',')[1];
                        resolve(base64);
                    };
                    reader.onerror = error => reject(error);
                });
            }

            function updateNavbarProfilePicture(profilePictureUrl, fullName) {
                const navbarPic = document.getElementById('navbarProfilePic');
                if (navbarPic && profilePictureUrl) {
                    navbarPic.src = profilePictureUrl;
                    console.log('DEBUG: Updated navbar profile picture with:', profilePictureUrl.substring(0, 50) + '...');
                } else if (navbarPic && fullName) {
                    // Fallback to initial letter if no profile picture
                    const initial = fullName.charAt(0).toUpperCase();
                    navbarPic.src = `data:image/svg+xml;base64,${btoa(`<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="20" cy="20" r="20" fill="#28a745"/><text x="20" y="27" font-family="Arial" font-size="20" fill="white" text-anchor="middle">${initial}</text></svg>`)}`;
                    console.log('DEBUG: Set navbar to initial letter:', initial);
                }
            }

            async function submitDropCourseForm() {
                const courseCode = document.getElementById('courseSelect').value;
                const confirmDrop = document.getElementById('confirmDrop').checked;

                if (!courseCode) {
                    alert('Please select a course to drop.');
                    return;
                }

                // No confirmation needed - proceed directly

                try {
                    // Call the drop course API
                    const response = await fetch('/api/student/drop', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: new URLSearchParams({
                            courseCode: courseCode
                        })
                    });

                    const result = await response.json();
                    if (result.success) {
                        // Close the modal
                        closeDropCourseModal();

                        // Refresh dashboard data silently
                        await loadStudentData();
                    } else {
                        alert(result.message || 'Failed to drop course');
                    }
                } catch (error) {
                    console.error('Error dropping course:', error);
                    alert('Failed to drop course. Please try again.');
                }
            }

            function viewCourseDetails(courseId) {
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const course = courses.find(c => c.id === courseId);
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                const grades = JSON.parse(localStorage.getItem('grades') || '{}');

                if (course) {
                    let details = `Course Details:\n\n`;
                    details += `Code: ${course.courseCode || course.code}\n`;
                    details += `Title: ${course.courseName || course.title}\n`;
                    details += `Teacher: ${course.teacherName}\n`;
                    details += `Credits: ${course.credits}\n`;
                    details += `Description: ${course.description || 'No description available'}\n\n`;

                    // Check if student has a grade for this course
                    const studentGrade = grades[course.id]?.[currentUser.id];
                    if (studentGrade) {
                        details += `Your Grade: ${studentGrade}\n`;
                    } else {
                        details += `Your Grade: Not graded yet\n`;
                    }

                    details += `Enrollment Date: ${new Date(course.students.find(s => s.id === currentUser.id)?.enrollmentDate).toLocaleDateString()}`;

                    alert(details);
                }
            }

            function viewAllEvents() {
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const enrolledCourses = courses.filter(course =>
                    course.students.some(student => student.id === currentUser.id)
                );

                if (enrolledCourses.length === 0) {
                    alert('You are not enrolled in any courses yet.');
                    return;
                }

                let events = 'Your Upcoming Events:\n\n';

                enrolledCourses.forEach((course, index) => {
                    events += `${index + 1}. ${course.courseCode || course.code} - Assignment Due\n`;
                    events += `   Due: Tomorrow, 11:59 PM\n\n`;

                    events += `${index + 2}. ${course.courseCode || course.code} - Quiz\n`;
                    events += `   Date: Friday, 2:00 PM\n\n`;

                    events += `${index + 3}. ${course.courseCode || course.code} - Final Exam\n`;
                    events += `   Date: Next Week, 10:00 AM\n\n`;
                });

                events += 'Total Events: ' + (enrolledCourses.length * 3);

                alert(events);
            }

            function viewMyGrades() {
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const grades = JSON.parse(localStorage.getItem('grades') || '{}');

                // Find courses where this student is enrolled
                const enrolledCourses = courses.filter(course =>
                    course.students.some(student => student.id === currentUser.id)
                );

                if (enrolledCourses.length === 0) {
                    alert('You are not enrolled in any courses yet.');
                    return;
                }

                let gradeReport = 'My Grade Report\n\n';
                let totalCredits = 0;
                let totalGradePoints = 0;

                enrolledCourses.forEach(course => {
                    const studentGrade = grades[course.id]?.[currentUser.id] || 'Not graded';
                    gradeReport += `${course.courseCode || course.code}: ${course.courseName || course.title}\n`;
                    gradeReport += `Teacher: ${course.teacherName}\n`;
                    gradeReport += `Credits: ${course.credits}\n`;
                    gradeReport += `Grade: ${studentGrade}\n\n`;

                    totalCredits += parseInt(course.credits);

                    // Calculate grade points (simple conversion)
                    if (studentGrade !== 'Not graded') {
                        let gradePoints = 0;
                        if (studentGrade.includes('A')) gradePoints = 4.0;
                        else if (studentGrade.includes('B')) gradePoints = 3.0;
                        else if (studentGrade.includes('C')) gradePoints = 2.0;
                        else if (studentGrade.includes('D')) gradePoints = 1.0;
                        else if (studentGrade.includes('F')) gradePoints = 0.0;
                        else if (!isNaN(studentGrade)) {
                            // If it's a percentage, convert to letter grade
                            const percentage = parseInt(studentGrade);
                            if (percentage >= 90) gradePoints = 4.0;
                            else if (percentage >= 80) gradePoints = 3.0;
                            else if (percentage >= 70) gradePoints = 2.0;
                            else if (percentage >= 60) gradePoints = 1.0;
                            else gradePoints = 0.0;
                        }

                        totalGradePoints += gradePoints * parseInt(course.credits);
                    }
                });

                const gpa = totalCredits > 0 ? (totalGradePoints / totalCredits).toFixed(2) : 'N/A';

                gradeReport += `\n--- Summary ---\n`;
                gradeReport += `Total Credits: ${totalCredits}\n`;
                gradeReport += `GPA: ${gpa}\n`;
                gradeReport += `Courses Enrolled: ${enrolledCourses.length}`;

                alert(gradeReport);
            }

            // Helper function to format dates for sorting
            function formatDateForSorting(dateValue) {
                try {
                    let date;
                    // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                    if (Array.isArray(dateValue) && dateValue.length >= 3) {
                        date = new Date(
                            dateValue[0],
                            dateValue[1] - 1, // Month is 0-indexed in JS Date
                            dateValue[2],
                            dateValue[3] || 0,
                            dateValue[4] || 0,
                            dateValue[5] || 0
                        );
                    } else if (typeof dateValue === 'object' && dateValue.year) {
                        // Handle LocalDateTime object format
                        date = new Date(
                            dateValue.year,
                            dateValue.monthValue - 1,
                            dateValue.dayOfMonth,
                            dateValue.hour || 0,
                            dateValue.minute || 0,
                            dateValue.second || 0
                        );
                    } else {
                        // Handle string format
                        date = new Date(dateValue);
                    }

                    return !isNaN(date.getTime()) ? date.getTime() : 0;
                } catch (e) {
                    console.error('Error formatting date for sorting:', e, dateValue);
                    return 0;
                }
            }

            // Helper function to format announcement dates for display
            function formatAnnouncementDate(dateValue) {
                try {
                    let date;
                    // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                    if (Array.isArray(dateValue) && dateValue.length >= 3) {
                        date = new Date(
                            dateValue[0],
                            dateValue[1] - 1, // Month is 0-indexed in JS Date
                            dateValue[2],
                            dateValue[3] || 0,
                            dateValue[4] || 0,
                            dateValue[5] || 0
                        );
                    } else if (typeof dateValue === 'object' && dateValue.year) {
                        // Handle LocalDateTime object format
                        date = new Date(
                            dateValue.year,
                            dateValue.monthValue - 1,
                            dateValue.dayOfMonth,
                            dateValue.hour || 0,
                            dateValue.minute || 0,
                            dateValue.second || 0
                        );
                    } else {
                        // Handle string format
                        date = new Date(dateValue);
                    }

                    if (!isNaN(date.getTime())) {
                        // Format date as YYYY-MM-DD HH:MMam/pm (same as teacher announcements)
                        const year = date.getFullYear();
                        const month = String(date.getMonth() + 1).padStart(2, '0');
                        const day = String(date.getDate()).padStart(2, '0');

                        // Format time as HH:MMam/pm
                        const hours = date.getHours();
                        const minutes = String(date.getMinutes()).padStart(2, '0');
                        const period = hours >= 12 ? 'pm' : 'am';

                        return `${year}-${month}-${day} ${hours}:${minutes}${period}`;
                    }
                } catch (e) {
                    console.error('Error formatting announcement date:', e, dateValue);
                }
                return 'Recently';
            }

            async function loadNotifications() {
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                const container = document.getElementById('notificationsContainer');

                console.log('🔍 DEBUG loadNotifications - currentUser:', currentUser);
                console.log('🔍 DEBUG loadNotifications - currentUser.id:', currentUser.id);

                if (!currentUser.id) {
                    console.log('❌ No user ID found, showing login message');
                    container.innerHTML = '<p class="text-muted text-center py-4"><i class="fas fa-exclamation-triangle me-2"></i>Please log in to view notifications.</p>';
                    return;
                }

                try {
                    // First, get student's enrolled courses from the backend API
                    let enrolledCourses = [];

                    try {
                        // Try to fetch courses from the backend API first
                        const coursesResponse = await fetch('/api/courses/student?studentId=' + currentUser.id);
                        if (coursesResponse.ok) {
                            enrolledCourses = await coursesResponse.json();
                            console.log('Student enrolled courses from API:', enrolledCourses);
                        } else {
                            console.warn('Failed to fetch courses from API, falling back to localStorage');
                            // Fallback to localStorage if API fails
                            const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                            enrolledCourses = courses.filter(course =>
                                course.students && course.students.some(student =>
                                    student.id === currentUser.id || student.username === currentUser.username
                                )
                            );
                        }
                    } catch (error) {
                        console.warn('Error fetching courses from API, using localStorage:', error);
                        // Fallback to localStorage
                        const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                        enrolledCourses = courses.filter(course =>
                            course.students && course.students.some(student =>
                                student.id === currentUser.id || student.username === currentUser.username
                            )
                        );
                    }

                    console.log('Final enrolled courses:', enrolledCourses);

                    let allAnnouncements = [];

                    // Fetch announcements for each enrolled course
                    for (const course of enrolledCourses) {
                        try {
                            const courseId = course.id;
                            const response = await fetch(`/api/announcements/course/${courseId}`);
                            if (response.ok) {
                                const result = await response.json();
                                const courseAnnouncements = result.announcements || [];
                                console.log(`Announcements for course ${course.courseCode || course.code}:`, courseAnnouncements);
                                allAnnouncements = allAnnouncements.concat(courseAnnouncements);
                            } else {
                                console.error(`Failed to fetch announcements for course ${courseId}:`, response.status);
                            }
                        } catch (error) {
                            console.error(`Error fetching announcements for course ${course.id}:`, error);
                        }
                    }

                    console.log('All announcements before filtering:', allAnnouncements);

                    // Filter out invalid announcements (teacher_id = 0 or null, invalid titles)
                    allAnnouncements = allAnnouncements.filter(announcement => {
                        const isValid = announcement.teacherId &&
                            announcement.teacherId !== '0' &&
                            announcement.teacherId !== 0 &&
                            announcement.title &&
                            announcement.title.trim() !== '' &&
                            announcement.teacherName &&
                            announcement.teacherName !== 'Unknown Teacher';

                        if (!isValid) {
                            console.log('🚫 Filtering out invalid announcement:', announcement);
                        }
                        return isValid;
                    });

                    console.log('All announcements after filtering:', allAnnouncements);

                    let html = '';

                    if (allAnnouncements.length === 0) {
                        html = '<p class="text-muted text-center py-4"><i class="fas fa-inbox me-2"></i>No announcements yet. Check back later for updates from your teachers.</p>';
                    } else {
                        // Sort announcements by date (newest first)
                        allAnnouncements.sort((a, b) => {
                            const dateA = formatDateForSorting(a.createdDate);
                            const dateB = formatDateForSorting(b.createdDate);
                            return dateB - dateA;
                        });

                        // Display announcements
                        allAnnouncements.forEach((announcement, index) => {
                            const priorityClass = announcement.priority === 'high' ? 'alert-danger' : 'alert-info';
                            const priorityIcon = announcement.priority === 'high' ? 'fas fa-exclamation-triangle' : 'fas fa-bullhorn';
                            const priorityText = announcement.priority === 'high' ? 'URGENT' : 'Announcement';

                            html += `
                            <div class="alert ${priorityClass} d-flex align-items-center justify-content-between mb-3">
                                <div class="d-flex align-items-center">
                                    <i class="${priorityIcon} me-3"></i>
                                    <div>
                                        <strong>${priorityText}:</strong> ${announcement.title}
                                        <br><div class="mt-1">${announcement.content}</div>
                                        <br><small class="text-muted">
                                            From: ${announcement.teacherName} | 
                                            Course: ${announcement.courseName} | 
                                            ${formatAnnouncementDate(announcement.createdDate)}
                                            ${announcement.priority === 'high' ? ' | <span class="badge bg-danger">HIGH PRIORITY</span>' : ''}
                                        </small>
                                    </div>
                                </div>
                            </div>
                        `;
                        });
                    }

                    container.innerHTML = html;

                } catch (error) {
                    console.error('Error loading notifications:', error);
                    container.innerHTML = '<p class="text-danger text-center py-4"><i class="fas fa-exclamation-triangle me-2"></i>Error loading notifications. Please try again later.</p>';
                }
            }








        </script>
    </body>

    </html>
    <script src='js/darkMode.js'></script>