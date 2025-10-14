<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Teacher Dashboard - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body class="bg-light">
        <nav class="navbar navbar-expand-lg navbar-dark bg-info">
            <div class="container">
                <a class="navbar-brand" href="#"><i class="fas fa-graduation-cap"></i> Course Management System</a>
                <div class="navbar-nav ms-auto">
                    <span class="navbar-text me-3">Welcome, <span id="teacherName">Teacher</span>!</span>
                    <a class="nav-link" href="index.jsp">Logout</a>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <div class="row">
                <div class="col-md-12">
                    <h2><i class="fas fa-chalkboard-teacher"></i> Teacher Dashboard</h2>
                    <hr>
                </div>
            </div>

            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card bg-info text-white">
                        <div class="card-body">
                            <h5 class="card-title">My Courses</h5>
                            <h2 id="myCoursesCount">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-success text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Students</h5>
                            <h2 id="totalStudentsCount">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-warning text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Credits</h5>
                            <h2 id="totalCredits">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-primary text-white">
                        <div class="card-body">
                            <h5 class="card-title">Actions</h5>
                            <button class="btn btn-light btn-sm" onclick="refreshData()"
                                style="color: #6366f1 !important;">Refresh</button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-8">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-book"></i> My Courses</h5>
                        </div>
                        <div class="card-body">
                            <div id="teacherCoursesTable">
                                <!-- Teacher's courses will be loaded here dynamically -->
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-tasks"></i> Quick Actions</h5>
                        </div>
                        <div class="card-body quick-actions">
                            <button class="btn btn-primary w-100 mb-2" onclick="openTeacherActionCenter()">
                                <i class="fas fa-tools"></i> Teacher Action Center
                            </button>
                            <button class="btn btn-info w-100 mb-2" onclick="manageAnnouncements()">
                                <i class="fas fa-bullhorn me-1"></i>Manage Announcements
                            </button>
                            <button class="btn btn-success w-100 mb-2" onclick="manageSchedule()">
                                <i class="fas fa-calendar-alt me-1"></i>Manage Schedule
                            </button>
                            <button class="btn btn-warning w-100 mb-2" onclick="manageAssignments()">
                                <i class="fas fa-tasks me-1"></i>Manage Assignments
                            </button>
                            <button class="btn btn-secondary w-100" onclick="toggleDarkMode()">
                                <i class="fas fa-moon"></i> Toggle Dark Mode
                            </button>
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
                // Apply saved theme
                const settings = JSON.parse(localStorage.getItem('systemSettings') || '{}');
                applyTheme(settings.darkMode || false);

                // Check for stored teacher session first (supports concurrent sessions)
                const storedTeacherUser = localStorage.getItem('teacherUser');
                if (storedTeacherUser) {
                    try {
                        const teacherUser = JSON.parse(storedTeacherUser);
                        console.log('🔍 Found stored teacher session:', teacherUser.username);

                        // Verify this is still a valid teacher session
                        if (teacherUser.role && teacherUser.role.toLowerCase() === 'teacher') {
                            // Update sessionStorage with teacher data
                            sessionStorage.setItem('currentUser', JSON.stringify(teacherUser));
                            sessionStorage.setItem('lastValidation', Date.now().toString());

                            // Restore auth token if available
                            const storedToken = localStorage.getItem('teacherAuthToken');
                            if (storedToken) {
                                sessionStorage.setItem('authToken', storedToken);
                            }

                            // Update UI
                            document.getElementById('teacherName').textContent = teacherUser.fullName || teacherUser.username;
                            document.title = `${teacherUser.fullName || teacherUser.username} - Teacher Dashboard - Course Management System`;

                            console.log('✅ Using stored teacher session, loading data...');
                            console.log('🔍 DEBUG: Current user in sessionStorage:', sessionStorage.getItem('currentUser'));

                            // Small delay to ensure sessionStorage is set before loading data
                            setTimeout(async () => {
                                await loadTeacherData();
                            }, 100);
                            return; // Skip server validation for stored sessions
                        }
                    } catch (e) {
                        console.warn('Invalid stored teacher data:', e);
                        localStorage.removeItem('teacherUser');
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

                            // Check if user is a teacher
                            if (user.role.toLowerCase() !== 'teacher') {
                                console.error('❌ User is not a teacher, redirecting to login');
                                clearSession();
                                window.location.href = 'index.jsp';
                                return;
                            }

                            // Store teacher session in localStorage for concurrent access
                            localStorage.setItem('teacherUser', JSON.stringify(user));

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
                            document.getElementById('teacherName').textContent = user.fullName || user.username;
                            document.title = `${user.fullName || user.username} - Teacher Dashboard - Course Management System`;

                            console.log('✅ Session validated, loading teacher data...');
                            // Load teacher data
                            await loadTeacherData();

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
                        // Don't redirect immediately on server errors
                        console.warn('Server error during session validation, continuing with cached data');
                    }
                } catch (error) {
                    console.error('❌ Error validating session:', error);
                    // Network error - don't redirect immediately
                    console.warn('Network error during session validation, continuing with cached data');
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
                localStorage.removeItem('teacherUser'); // Clear stored teacher session
                localStorage.removeItem('teacherAuthToken'); // Clear stored teacher token
                console.log('🧹 Session data cleared');
            }

            async function restoreTeacherSession() {
                const storedTeacherUser = localStorage.getItem('teacherUser');
                const storedToken = localStorage.getItem('teacherAuthToken');

                if (!storedTeacherUser || !storedToken) {
                    console.log('❌ No stored teacher session or token available');
                    return false;
                }

                try {
                    console.log('🔄 Attempting to restore teacher session with token...');

                    // Try to restore session using token
                    const response = await fetch('/api/session/restore', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json'
                        },
                        body: JSON.stringify({
                            token: storedToken,
                            role: 'teacher'
                        })
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            console.log('✅ Teacher session restored successfully');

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

            async function loadTeacherData() {
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                console.log('🔍 DEBUG: loadTeacherData called, currentUser:', currentUser);

                if (!currentUser.id) {
                    console.error('❌ No current user found or user has no ID');
                    return;
                }

                try {
                    console.log('📡 Fetching dashboard stats from /api/teacher/dashboard-stats');
                    // Fetch dashboard stats from API
                    const statsResponse = await fetch('/api/teacher/dashboard-stats', { credentials: 'same-origin' });
                    console.log('📊 Stats response status:', statsResponse.status, statsResponse.statusText);

                    if (statsResponse.ok) {
                        const statsResult = await statsResponse.json();
                        console.log('📊 Stats result:', statsResult);
                        if (statsResult.success) {
                            document.getElementById('myCoursesCount').textContent = statsResult.stats.courseCount;
                            document.getElementById('totalStudentsCount').textContent = statsResult.stats.studentCount;
                            document.getElementById('totalCredits').textContent = statsResult.stats.totalCredits;
                            console.log('✅ Dashboard stats updated successfully');
                        } else {
                            console.error('❌ Stats API returned success=false:', statsResult.message);
                        }
                    } else {
                        console.error('❌ Stats API failed:', statsResponse.status, await statsResponse.text());

                        // Check if it's an authentication error and we have stored user data
                        if ((statsResponse.status === 403 || statsResponse.status === 401) && localStorage.getItem('teacherUser')) {
                            console.log('🔄 Server session unavailable for stats, attempting to restore...');

                            // Try to restore the session
                            const restored = await restoreTeacherSession();
                            if (restored) {
                                console.log('✅ Session restored, retrying stats...');
                                // Retry the stats call
                                const retryStatsResponse = await fetch('/api/teacher/dashboard-stats', { credentials: 'same-origin' });
                                if (retryStatsResponse.ok) {
                                    const retryStatsResult = await retryStatsResponse.json();
                                    if (retryStatsResult.success) {
                                        document.getElementById('myCoursesCount').textContent = retryStatsResult.stats.courseCount;
                                        document.getElementById('totalStudentsCount').textContent = retryStatsResult.stats.studentCount;
                                        document.getElementById('totalCredits').textContent = retryStatsResult.stats.totalCredits;
                                        console.log('✅ Dashboard stats updated after restoration');
                                    }
                                }
                            }
                        }
                    }

                    console.log('📡 Fetching courses from /api/teacher/my-courses');
                    // Fetch teacher's courses from API
                    const coursesResponse = await fetch('/api/teacher/my-courses', { credentials: 'same-origin' });
                    console.log('📚 Courses response status:', coursesResponse.status, coursesResponse.statusText);

                    if (coursesResponse.ok) {
                        const coursesResult = await coursesResponse.json();
                        console.log('📚 Courses result:', coursesResult);
                        if (coursesResult.success) {
                            console.log('✅ Loading', coursesResult.courses.length, 'courses');
                            loadTeacherCourses(coursesResult.courses);
                        } else {
                            console.error('❌ Courses API returned success=false:', coursesResult.message);
                            loadTeacherCourses([]);
                        }
                    } else {
                        console.error('❌ Courses API failed:', coursesResponse.status, await coursesResponse.text());

                        // Check if it's an authentication error and we have stored user data
                        if ((coursesResponse.status === 403 || coursesResponse.status === 401) && localStorage.getItem('teacherUser')) {
                            console.log('🔄 Server session unavailable for courses, attempting to restore...');

                            // Try to restore the session
                            const restored = await restoreTeacherSession();
                            if (restored) {
                                console.log('✅ Session restored, retrying courses...');
                                // Retry the courses call
                                const retryCoursesResponse = await fetch('/api/teacher/my-courses', { credentials: 'same-origin' });
                                if (retryCoursesResponse.ok) {
                                    const retryCoursesResult = await retryCoursesResponse.json();
                                    if (retryCoursesResult.success) {
                                        console.log('✅ Loading', retryCoursesResult.courses.length, 'courses after restoration');
                                        loadTeacherCourses(retryCoursesResult.courses);
                                    } else {
                                        loadTeacherCourses([]);
                                    }
                                } else {
                                    loadTeacherCourses([]);
                                }
                            } else {
                                loadTeacherCourses([]);
                            }
                        } else {
                            loadTeacherCourses([]);
                        }
                    }
                } catch (error) {
                    console.error('❌ Error loading teacher data:', error);
                    // Show default values on error
                    document.getElementById('myCoursesCount').textContent = '0';
                    document.getElementById('totalStudentsCount').textContent = '0';
                    document.getElementById('totalCredits').textContent = '0';
                    loadTeacherCourses([]);
                }
            }

            function loadTeacherCourses(myCourses) {
                const container = document.getElementById('teacherCoursesTable');

                if (myCourses.length === 0) {
                    container.innerHTML = '<p class="text-muted">You have not been assigned to any courses yet. Contact the administrator.</p>';
                    return;
                }

                let html = `
                <table class="table table-striped">
                    <thead>
                        <tr>
                            <th>Course Code</th>
                            <th>Title</th>
                            <th>Students</th>
                            <th>Credits</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
            `;

                myCourses.forEach(course => {
                    html += `
                    <tr>
                        <td>${course.courseCode}</td>
                        <td>${course.courseName}</td>
                        <td>${course.studentCount}</td>
                        <td>${course.credits}</td>
                        <td>
                            <button class="btn btn-sm btn-primary" onclick="viewCourseStudents(${course.id})">View Students</button>
                            <button class="btn btn-sm btn-info" onclick="viewCourseDetails(${course.id})">Course Details</button>
                        </td>
                    </tr>
                `;
                });

                html += '</tbody></table>';
                container.innerHTML = html;
            }

            async function viewCourseStudents(courseId) {
                try {
                    const response = await fetch(`/api/teacher/course-students?courseId=${courseId}`);

                    if (!response.ok) {
                        console.error('Failed to fetch student data:', response.status, await response.text());
                        showErrorModal('Failed to fetch student data. This feature is still being set up.');
                        return;
                    }

                    const result = await response.json();

                    if (!result.success || result.students.length === 0) {
                        showInfoModal('No students enrolled in this course yet.');
                        return;
                    }

                    // Get course info for display
                    const coursesResponse = await fetch('/api/teacher/my-courses');
                    let courseName = 'Course';
                    let courseCode = 'N/A';

                    if (coursesResponse.ok) {
                        const coursesResult = await coursesResponse.json();
                        if (coursesResult.success) {
                            const course = coursesResult.courses.find(c => c.id === courseId);
                            if (course) {
                                courseName = course.courseName;
                                courseCode = course.courseCode;
                            }
                        }
                    }

                    showStudentsModal(courseCode, courseName, result.students);

                } catch (error) {
                    console.error('Error fetching course students:', error);
                    showErrorModal('Error loading student data. Please try again.');
                }
            }

            async function viewCourseDetails(courseId) {
                try {
                    const coursesResponse = await fetch('/api/teacher/my-courses');

                    if (!coursesResponse.ok) {
                        showErrorModal('Failed to fetch course details.');
                        return;
                    }

                    const coursesResult = await coursesResponse.json();
                    if (!coursesResult.success) {
                        showErrorModal('Failed to load course details.');
                        return;
                    }

                    const course = coursesResult.courses.find(c => c.id === courseId);
                    if (!course) {
                        showErrorModal('Course not found.');
                        return;
                    }

                    showCourseDetailsModal(course);

                } catch (error) {
                    console.error('Error fetching course details:', error);
                    showErrorModal('Error loading course details. Please try again.');
                }
            }

            function refreshData() {
                loadTeacherData();
            }

            async function openTeacherActionCenter() {
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');

                if (!currentUser.id) {
                    alert('Please log in to access the action center.');
                    return;
                }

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

                    // Fetch teacher's courses from API
                    const coursesResponse = await fetch('/api/teacher/my-courses');

                    // Remove loading modal
                    const loadingModal = document.getElementById('loadingModal');
                    if (loadingModal) loadingModal.remove();

                    let myCourses = [];
                    if (coursesResponse.ok) {
                        const coursesResult = await coursesResponse.json();
                        if (coursesResult.success) {
                            myCourses = coursesResult.courses;
                        }
                    }

                    if (myCourses.length === 0) {
                        // Show modal anyway but with disabled buttons and instructions
                        console.log('No courses found, showing empty modal');
                    }

                    // Build course options for dropdowns
                    let courseOptionsHTML = '';
                    if (myCourses.length === 0) {
                        courseOptionsHTML = '<option value="">No courses assigned - Contact admin to assign courses</option>';
                    } else {
                        myCourses.forEach(course => {
                            courseOptionsHTML += `<option value="${course.id}">${course.courseCode}: ${course.courseName}</option>`;
                        });
                    }

                    const modalHTML = `
                    <div class="modal fade" id="teacherActionModal" tabindex="-1" aria-hidden="true">
                        <div class="modal-dialog modal-lg modal-dialog-centered">
                            <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.1);">
                                <div class="modal-header" style="background: #fff; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                    <h5 class="modal-title fw-bold text-dark mb-0">
                                        <i class="fas fa-chalkboard-teacher me-2" style="color: #2196F3;"></i>
                                        Teacher Action Center
                                    </h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <div class="modal-body p-4" style="background: #f8f9fa;">
                                    <!-- Action Cards -->
                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <div class="card border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08); transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'; this.style.boxShadow='0 8px 24px rgba(0,0,0,0.12)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 2px 8px rgba(0,0,0,0.08)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3" style="width: 56px; height: 56px; background: #E3F2FD; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-plus" style="color: #2196F3; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark">Create Assignment</h6>
                                                            <small class="text-muted">Add assignments for courses</small>
                                                        </div>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Course</label>
                                                        <select class="form-select form-select-sm" id="assignmentCourse">
                                                            <option value="">Select Course</option>
                                                            ${courseOptionsHTML}
                                                        </select>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Title</label>
                                                        <input type="text" class="form-control form-control-sm" id="assignmentTitle" placeholder="Assignment title">
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Description</label>
                                                        <textarea class="form-control form-control-sm" id="assignmentDescription" rows="2" placeholder="Description"></textarea>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Due Date</label>
                                                        <input type="date" class="form-control form-control-sm" id="assignmentDueDate">
                                                    </div>
                                                    <button class="btn w-100 fw-medium" onclick="submitAssignment()" style="background: #2196F3; color: white; border: none; border-radius: 8px; padding: 8px;">
                                                        <i class="fas fa-plus me-2"></i>Create Assignment
                                                    </button>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="col-md-6">
                                            <div class="card border-0" style="border-radius: 12px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.08); transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'; this.style.boxShadow='0 8px 24px rgba(0,0,0,0.12)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 2px 8px rgba(0,0,0,0.08)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-3">
                                                        <div class="rounded-circle me-3" style="width: 56px; height: 56px; background: #E8F5E8; display: flex; align-items: center; justify-content: center;">
                                                            <i class="fas fa-check" style="color: #4CAF50; font-size: 24px;"></i>
                                                        </div>
                                                        <div>
                                                            <h6 class="mb-1 fw-bold text-dark">Grade Students</h6>
                                                            <small class="text-muted">Submit grades</small>
                                                        </div>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Course</label>
                                                        <select class="form-select form-select-sm" id="gradingCourse">
                                                            <option value="">Select Course</option>
                                                            ${courseOptionsHTML}
                                                        </select>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Student</label>
                                                        <select class="form-select form-select-sm" id="gradingStudent" disabled>
                                                            <option value="">Select Student</option>
                                                        </select>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Grade</label>
                                                        <input type="text" class="form-control form-control-sm" id="gradeValue" placeholder="A, B, C, D, F or 0-100">
                                                    </div>
                                                    <button class="btn w-100 fw-medium" onclick="submitGrade()" style="background: #4CAF50; color: white; border: none; border-radius: 8px; padding: 8px;">
                                                        <i class="fas fa-check me-2"></i>Submit Grade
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
                                                            <h6 class="mb-1 fw-bold text-dark">Class Schedule</h6>
                                                            <small class="text-muted">Set class times</small>
                                                        </div>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Course</label>
                                                        <select class="form-select form-select-sm" id="scheduleCourse">
                                                            <option value="">Select Course</option>
                                                            ${courseOptionsHTML}
                                                        </select>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Day</label>
                                                        <select class="form-select form-select-sm" id="scheduleDay">
                                                            <option value="">Select Day</option>
                                                            <option value="Monday">Monday</option>
                                                            <option value="Tuesday">Tuesday</option>
                                                            <option value="Wednesday">Wednesday</option>
                                                            <option value="Thursday">Thursday</option>
                                                            <option value="Friday">Friday</option>
                                                        </select>
                                                    </div>
                                                    <div class="row mb-3">
                                                        <div class="col-6">
                                                            <label class="form-label">Start</label>
                                                            <input type="time" class="form-control form-control-sm" id="scheduleStartTime">
                                                        </div>
                                                        <div class="col-6">
                                                            <label class="form-label">End</label>
                                                            <input type="time" class="form-control form-control-sm" id="scheduleEndTime">
                                                        </div>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label">Location</label>
                                                        <input type="text" class="form-control form-control-sm" id="scheduleLocation" placeholder="Room/Location">
                                                    </div>
                                                    <button class="btn w-100 fw-medium" onclick="submitClassSchedule()" style="background: #FF9800; color: white; border: none; border-radius: 8px; padding: 8px;">
                                                        <i class="fas fa-clock me-2"></i>Set Schedule
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-md-6">
                                            <div class="card border-0" style="border-radius: 16px; background: linear-gradient(145deg, #fff, #fcfaff); box-shadow: 0 4px 20px rgba(156, 39, 176, 0.15); transition: all 0.3s ease;" onmouseover="this.style.transform='translateY(-4px)'; this.style.boxShadow='0 8px 30px rgba(156, 39, 176, 0.25)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 4px 20px rgba(156, 39, 176, 0.15)'">
                                                <div class="card-body p-4">
                                                    <div class="d-flex align-items-center mb-4">
                                                        <div class="rounded-circle me-3" style="width: 60px; height: 60px; background: linear-gradient(135deg, #9C27B0, #673AB7); display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 10px rgba(156, 39, 176, 0.3);">
                                                            <i class="fas fa-bullhorn" style="color: white; font-size: 26px;"></i>
                                                        </div>
                                                        <div>
                                                            <h5 class="mb-1 fw-bold" style="color: #6a1b9a;">Announcements</h5>
                                                            <small class="text-muted">Notify students instantly</small>
                                                        </div>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label fw-medium" style="color: #6a1b9a;">Target Course</label>
                                                        <select class="form-select form-select-sm" id="announcementCourse" style="border-radius: 8px; border-color: #e1bee7; padding: 10px; box-shadow: 0 2px 5px rgba(0,0,0,0.05);">
                                                            <option value="all">All My Courses</option>
                                                            ${courseOptionsHTML}
                                                        </select>
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label fw-medium" style="color: #6a1b9a;">Title</label>
                                                        <input type="text" class="form-control" id="announcementTitle" placeholder="Enter announcement title" style="border-radius: 8px; border-color: #e1bee7; padding: 10px; box-shadow: 0 2px 5px rgba(0,0,0,0.05);">
                                                    </div>
                                                    <div class="mb-3">
                                                        <label class="form-label fw-medium" style="color: #6a1b9a;">Message</label>
                                                        <textarea class="form-control" id="announcementMessage" rows="3" placeholder="Type your message here..." style="border-radius: 8px; border-color: #e1bee7; padding: 10px; box-shadow: 0 2px 5px rgba(0,0,0,0.05);"></textarea>
                                                    </div>
                                                    <div class="mb-4">
                                                        <div class="form-check custom-toggle">
                                                            <input type="checkbox" class="form-check-input" id="urgentCheck">
                                                            <label class="form-check-label fw-medium d-flex align-items-center" for="urgentCheck">
                                                                <span class="toggle-button me-2">
                                                                    <span class="toggle-track"></span>
                                                                    <span class="toggle-thumb"></span>
                                                                </span>
                                                                <span style="color: #6a1b9a;">Mark as Urgent</span>
                                                            </label>
                                                        </div>
                                                    </div>
                                                    <style>
                                                        .custom-toggle .form-check-input {
                                                            display: none;
                                                        }
                                                        .toggle-button {
                                                            position: relative;
                                                            display: inline-block;
                                                            width: 40px;
                                                            height: 20px;
                                                        }
                                                        .toggle-track {
                                                            position: absolute;
                                                            top: 0;
                                                            left: 0;
                                                            right: 0;
                                                            bottom: 0;
                                                            background-color: #e0e0e0;
                                                            border-radius: 34px;
                                                            transition: 0.4s;
                                                        }
                                                        .toggle-thumb {
                                                            position: absolute;
                                                            height: 16px;
                                                            width: 16px;
                                                            left: 2px;
                                                            bottom: 2px;
                                                            background-color: white;
                                                            border-radius: 50%;
                                                            transition: 0.4s;
                                                        }
                                                        .form-check-input:checked + .form-check-label .toggle-track {
                                                            background-color: #9C27B0;
                                                        }
                                                        .form-check-input:checked + .form-check-label .toggle-thumb {
                                                            transform: translateX(20px);
                                                        }
                                                    </style>
                                                    <button class="btn w-100 fw-medium" onclick="submitAnnouncement()" style="background: linear-gradient(135deg, #9C27B0, #673AB7); color: white; border: none; border-radius: 10px; padding: 12px; box-shadow: 0 4px 15px rgba(156, 39, 176, 0.3); transition: all 0.3s;" onmouseover="this.style.transform='translateY(-2px)'; this.style.boxShadow='0 6px 20px rgba(156, 39, 176, 0.4)'" onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='0 4px 15px rgba(156, 39, 176, 0.3)'">
                                                        <i class="fas fa-paper-plane me-2"></i>Send Announcement
                                                    </button>
                                                </div>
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
                    const existingModal = document.getElementById('teacherActionModal');
                    if (existingModal) {
                        existingModal.remove();
                    }

                    // Add modal to body
                    document.body.insertAdjacentHTML('beforeend', modalHTML);

                    // Show modal
                    const modal = new bootstrap.Modal(document.getElementById('teacherActionModal'));
                    modal.show();

                    // Setup course selection for grading with API
                    setupGradingCourseSelection(myCourses);

                } catch (error) {
                    console.error('Error opening teacher action center:', error);
                    // Remove loading modal if it exists
                    const loadingModal = document.getElementById('loadingModal');
                    if (loadingModal) loadingModal.remove();
                    alert('Failed to load Teacher Action Center. Please try again.');
                }
            }

            function setupGradingCourseSelection(myCourses) {
                document.getElementById('gradingCourse').addEventListener('change', async function () {
                    const courseId = this.value;
                    const studentSelect = document.getElementById('gradingStudent');

                    studentSelect.innerHTML = '<option value="">Select Student</option>';

                    if (!courseId) {
                        studentSelect.disabled = true;
                        return;
                    }

                    try {
                        const response = await fetch(`/api/teacher/course-students?courseId=${courseId}`);
                        if (response.ok) {
                            const result = await response.json();
                            if (result.success && result.students.length > 0) {
                                result.students.forEach(student => {
                                    studentSelect.innerHTML += `<option value="${student.id}">${student.fullName} (${student.username})</option>`;
                                });
                                studentSelect.disabled = false;
                            } else {
                                studentSelect.disabled = true;
                            }
                        } else {
                            studentSelect.disabled = true;
                        }
                    } catch (error) {
                        console.error('Error fetching students:', error);
                        studentSelect.disabled = true;
                    }
                });
            }

            async function submitAssignment() {
                console.log('📚 submitAssignment function called');

                const courseElement = document.getElementById('assignmentCourse');
                const titleElement = document.getElementById('assignmentTitle');
                const descriptionElement = document.getElementById('assignmentDescription');
                const dueDateElement = document.getElementById('assignmentDueDate');

                console.log('📋 Assignment Elements found:', {
                    courseElement: !!courseElement,
                    titleElement: !!titleElement,
                    descriptionElement: !!descriptionElement,
                    dueDateElement: !!dueDateElement
                });

                const courseId = courseElement ? courseElement.value : null;
                const title = titleElement ? titleElement.value : null;
                const description = descriptionElement ? descriptionElement.value : null;
                const dueDate = dueDateElement ? dueDateElement.value : null;

                console.log('📝 Assignment Form values:', { courseId, title, description, dueDate });

                if (!courseId || courseId === '') {
                    alert('No courses assigned. Please contact the administrator to assign courses to you first.');
                    return;
                }

                if (!title || !description || !dueDate) {
                    alert('Please fill in all fields.');
                    return;
                }

                try {
                    const formData = new URLSearchParams();
                    formData.append('courseId', courseId);
                    formData.append('title', title);
                    formData.append('description', description);
                    formData.append('dueDate', dueDate);

                    const response = await fetch('/api/teacher/create-assignment', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: formData
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            alert(`✅ Assignment Created Successfully!\n\nTitle: ${title}\nDue Date: ${new Date(dueDate).toLocaleDateString()}\n\nStudents will be notified automatically.`);

                            // Clear form
                            document.getElementById('assignmentCourse').value = '';
                            document.getElementById('assignmentTitle').value = '';
                            document.getElementById('assignmentDescription').value = '';
                            document.getElementById('assignmentDueDate').value = '';
                        } else {
                            alert('Failed to create assignment: ' + result.message);
                        }
                    } else {
                        const errorText = await response.text();
                        console.error('Assignment creation failed:', response.status, errorText);
                        if (response.status === 401 || response.status === 403) {
                            alert('Session expired. Please log in again.');
                            window.location.href = 'index.jsp';
                        } else {
                            alert('Failed to create assignment: ' + (errorText || 'Please try again.'));
                        }
                    }
                } catch (error) {
                    console.error('Error creating assignment:', error);
                    alert('Error occurred while creating assignment. Please try again.');
                }
            }

            async function submitGrade() {
                console.log('🎓 submitGrade function called');

                const courseElement = document.getElementById('gradingCourse');
                const studentElement = document.getElementById('gradingStudent');
                const gradeElement = document.getElementById('gradeValue');

                console.log('📋 Elements found:', {
                    courseElement: !!courseElement,
                    studentElement: !!studentElement,
                    gradeElement: !!gradeElement
                });

                const courseId = courseElement ? courseElement.value : null;
                const studentId = studentElement ? studentElement.value : null;
                const gradeValue = gradeElement ? gradeElement.value : null;

                console.log('📝 Form values:', { courseId, studentId, gradeValue });

                if (!courseId || courseId === '') {
                    alert('No courses assigned. Please contact the administrator to assign courses to you first.');
                    return;
                }

                if (!studentId || !gradeValue) {
                    alert('Please fill in all fields.');
                    return;
                }

                // Validate grade format
                const gradePattern = /^([A-F][+-]?|\d{1,3})$/;
                if (!gradePattern.test(gradeValue.toUpperCase())) {
                    alert('Invalid grade format. Please use A, B, C, D, F, or percentage (0-100).');
                    return;
                }

                try {
                    const formData = new URLSearchParams();
                    formData.append('courseId', courseId);
                    formData.append('studentId', studentId);
                    formData.append('grade', gradeValue.toUpperCase());

                    const response = await fetch('/api/teacher/submit-grade', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: formData
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            const studentOption = document.getElementById('gradingStudent').selectedOptions[0];
                            const studentName = studentOption ? studentOption.text.split(' (')[0] : 'Student';

                            alert(`✅ Grade Submitted Successfully!\n\nStudent: ${studentName}\nGrade: ${gradeValue.toUpperCase()}`);

                            // Clear form
                            document.getElementById('gradingCourse').value = '';
                            document.getElementById('gradingStudent').value = '';
                            document.getElementById('gradeValue').value = '';
                            document.getElementById('gradingStudent').disabled = true;
                        } else {
                            alert('Failed to submit grade: ' + result.message);
                        }
                    } else {
                        const errorText = await response.text();
                        console.error('Grade submission failed:', response.status, errorText);
                        if (response.status === 401 || response.status === 403) {
                            alert('Session expired. Please log in again.');
                            window.location.href = 'index.jsp';
                        } else {
                            alert('Failed to submit grade: ' + (errorText || 'Please try again.'));
                        }
                    }
                } catch (error) {
                    console.error('Error submitting grade:', error);
                    alert('Error occurred while submitting grade. Please try again.');
                }
            }

            async function submitClassSchedule() {
                console.log('🕰️ submitClassSchedule function called');

                const courseElement = document.getElementById('scheduleCourse');
                const dayElement = document.getElementById('scheduleDay');
                const startTimeElement = document.getElementById('scheduleStartTime');
                const endTimeElement = document.getElementById('scheduleEndTime');
                const locationElement = document.getElementById('scheduleLocation');

                console.log('📋 Schedule Elements found:', {
                    courseElement: !!courseElement,
                    dayElement: !!dayElement,
                    startTimeElement: !!startTimeElement,
                    endTimeElement: !!endTimeElement,
                    locationElement: !!locationElement
                });

                const courseId = courseElement ? courseElement.value : null;
                const day = dayElement ? dayElement.value : null;
                const startTime = startTimeElement ? startTimeElement.value : null;
                const endTime = endTimeElement ? endTimeElement.value : null;
                const location = locationElement ? locationElement.value : null;

                console.log('📝 Schedule Form values:', { courseId, day, startTime, endTime, location });

                if (!courseId || !day || !startTime || !endTime || !location) {
                    alert('Please fill in all fields.');
                    return;
                }

                try {
                    const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');

                    const formData = new URLSearchParams();
                    formData.append('teacherId', currentUser.id);
                    formData.append('courseId', courseId);
                    formData.append('day', day);
                    formData.append('startTime', startTime);
                    formData.append('endTime', endTime);
                    formData.append('location', location);

                    const response = await fetch('/api/teacher/schedule-class-schedule', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: formData
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            alert(`✅ Class Schedule Set Successfully!\n\nDay: ${day}\nTime: ${startTime} - ${endTime}\nLocation: ${location}\n\nStudents can now see your class schedule.`);

                            // Clear form
                            document.getElementById('scheduleCourse').value = '';
                            document.getElementById('scheduleDay').value = '';
                            document.getElementById('scheduleStartTime').value = '';
                            document.getElementById('scheduleEndTime').value = '';
                            document.getElementById('scheduleLocation').value = '';
                        } else {
                            alert('Failed to set class schedule: ' + result.message);
                        }
                    } else {
                        alert('Failed to set class schedule. Please try again.');
                    }
                } catch (error) {
                    console.error('Error setting class schedule:', error);
                    alert('Error occurred while setting class schedule. Please try again.');
                }
            }

            async function submitAnnouncement() {
                console.log('🚀 submitAnnouncement function called');

                const courseElement = document.getElementById('announcementCourse');
                const courseId = courseElement.value;
                const title = document.getElementById('announcementTitle').value;
                const message = document.getElementById('announcementMessage').value;
                const isUrgent = document.getElementById('urgentCheck').checked;

                console.log('📝 Form data:', { courseId, title, message, isUrgent });

                if (!title || !message) {
                    alert('Please fill in the title and message.');
                    return;
                }

                // Get current user data
                const currentUser = JSON.parse(sessionStorage.getItem('currentUser') || '{}');
                console.log('👤 Current user:', currentUser);

                if (!currentUser.id) {
                    alert('Please log in to send announcements.');
                    return;
                }

                try {
                    // Determine course to announce to
                    let targetCourseId = courseId;
                    let courseName = "All Courses";

                    if (courseId === 'all' || !courseId) {
                        // Get the first available course from the dropdown
                        const courseOptions = courseElement.querySelectorAll('option:not([value="all"])');
                        if (courseOptions.length > 0) {
                            targetCourseId = courseOptions[0].value;
                            courseName = courseOptions[0].textContent;
                        } else {
                            targetCourseId = '2001'; // Default fallback if no courses available
                            courseName = "Default Course";
                        }
                    } else {
                        // Get the selected course name from the dropdown
                        const selectedOption = courseElement.selectedOptions[0];
                        courseName = selectedOption ? selectedOption.textContent : "Selected Course";
                    }

                    const priority = isUrgent ? 'high' : 'low';

                    console.log('📤 Sending request with:', {
                        courseId: targetCourseId,
                        teacherId: currentUser.id,
                        title: title,
                        content: message,
                        priority: priority
                    });

                    // Create form data
                    const formData = new URLSearchParams();
                    formData.append('courseId', targetCourseId);
                    formData.append('teacherId', currentUser.id.toString());
                    formData.append('title', title);
                    formData.append('content', message);
                    formData.append('priority', priority);

                    const response = await fetch('/api/announcements/create', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                            'Accept': 'application/json'
                        },
                        body: formData
                    });

                    console.log('📨 Response status:', response.status);
                    const result = await response.json();
                    console.log('📨 Response data:', result);

                    if (response.ok && result.success) {
                        const urgencyTag = isUrgent ? '[URGENT] ' : '';
                        const emailTag = isUrgent ? ' (Email sent)' : '';

                        // Create a Bootstrap success modal instead of alert
                        const successModal = document.createElement('div');
                        successModal.className = 'modal fade';
                        successModal.id = 'announcementSuccessModal';
                        successModal.setAttribute('tabindex', '-1');
                        successModal.setAttribute('aria-hidden', 'true');

                        successModal.innerHTML = `
                        <div class="modal-dialog modal-dialog-centered">
                            <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.1);">
                                <div class="modal-header bg-success text-white" style="border-radius: 16px 16px 0 0; border-bottom: none;">
                                    <h5 class="modal-title"><i class="fas fa-check-circle me-2"></i>Announcement Sent!</h5>
                                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                                </div>
                                <div class="modal-body p-4">
                                    <div class="text-center mb-4">
                                        <div class="rounded-circle mx-auto mb-3" style="width: 80px; height: 80px; background: #d4edda; display: flex; align-items: center; justify-content: center;">
                                            <i class="fas fa-paper-plane" style="font-size: 40px; color: #28a745;"></i>
                                        </div>
                                        <h4 class="text-success">Success!</h4>
                                        <p class="text-muted">Your announcement has been sent successfully.</p>
                                    </div>
                                    <div class="card bg-light mb-3" style="border-radius: 12px;">
                                        <div class="card-body">
                                            <h6 class="card-subtitle mb-2 text-muted">Announcement Details</h6>
                                            <p class="card-text"><strong>Title:</strong> ${urgencyTag}${title}</p>
                                            <p class="card-text"><strong>Course:</strong> ${courseName}</p>
                                            <p class="card-text"><strong>Priority:</strong> ${priority}${emailTag}</p>
                                        </div>
                                    </div>
                                </div>
                                <div class="modal-footer" style="border-top: none;">
                                    <button type="button" class="btn btn-success" data-bs-dismiss="modal">Close</button>
                                </div>
                            </div>
                        </div>
                    `;

                        document.body.appendChild(successModal);
                        const bsModal = new bootstrap.Modal(successModal);
                        bsModal.show();

                        // Remove modal from DOM after it's hidden
                        successModal.addEventListener('hidden.bs.modal', function () {
                            document.body.removeChild(successModal);
                        });

                        // Clear form
                        document.getElementById('announcementCourse').value = 'all';
                        document.getElementById('announcementTitle').value = '';
                        document.getElementById('announcementMessage').value = '';
                        document.getElementById('urgentCheck').checked = false;

                    } else {
                        console.error('❌ API Error:', result);
                        alert(`❌ Failed to send announcement: ${result.message || 'Unknown error'}`);
                    }

                } catch (error) {
                    console.error('❌ Network Error:', error);
                    alert('❌ Network error occurred. Please check console for details.');
                }
            }

            // Legacy functions for backward compatibility
            function createAssignment() {
                openTeacherActionCenter();
            }

            function gradeSubmissions() {
                openTeacherActionCenter();
            }

            function scheduleClassSchedule() {
                openTeacherActionCenter();
            }

            // Legacy alias
            function scheduleOfficeHours() {
                openTeacherActionCenter();
            }

            function sendAnnouncements() {
                openTeacherActionCenter();
            }

            // Functions for managing announcements, schedules, and assignments
            function manageAnnouncements() {
                window.location.href = 'teacher-announcements.jsp';
            }

            function manageSchedule() {
                window.location.href = 'teacher-schedules.jsp';
            }

            function manageAssignments() {
                window.location.href = 'teacher-assignments.jsp';
            }

            // Function to delete announcement
            async function deleteAnnouncement(announcementId) {
                if (confirm('Are you sure you want to delete this announcement?')) {
                    try {
                        const response = await fetch(`/api/teacher/delete-announcement?id=${announcementId}`, {
                            method: 'DELETE'
                        });

                        const result = await response.json();

                        if (result.success) {
                            alert('Announcement deleted successfully!');
                            // Refresh the announcements list
                            loadAnnouncements();
                        } else {
                            alert(`Failed to delete announcement: ${result.message}`);
                        }
                    } catch (error) {
                        console.error('Error deleting announcement:', error);
                        alert('Error deleting announcement. Please try again.');
                    }
                }
            }

            // Function to delete schedule
            async function deleteSchedule(scheduleId) {
                if (confirm('Are you sure you want to delete this schedule?')) {
                    try {
                        const response = await fetch(`/api/teacher/delete-schedule?id=${scheduleId}`, {
                            method: 'DELETE'
                        });

                        const result = await response.json();

                        if (result.success) {
                            alert('Schedule deleted successfully!');
                            // Refresh the schedules list
                            loadSchedules();
                        } else {
                            alert(`Failed to delete schedule: ${result.message}`);
                        }
                    } catch (error) {
                        console.error('Error deleting schedule:', error);
                        alert('Error deleting schedule. Please try again.');
                    }
                }
            }

            // Function to delete assignment
            async function deleteAssignment(assignmentId) {
                if (confirm('Are you sure you want to delete this assignment?')) {
                    try {
                        const response = await fetch(`/api/teacher/delete-assignment?id=${assignmentId}`, {
                            method: 'DELETE'
                        });

                        const result = await response.json();

                        if (result.success) {
                            alert('Assignment deleted successfully!');
                            // Refresh the assignments list
                            loadAssignments();
                        } else {
                            alert(`Failed to delete assignment: ${result.message}`);
                        }
                    } catch (error) {
                        console.error('Error deleting assignment:', error);
                        alert('Error deleting assignment. Please try again.');
                    }
                }
            }

            // Professional Modal Functions
            function showCourseDetailsModal(course) {
                const modalHTML = `
                <div class="modal fade" id="courseDetailsModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.15);">
                            <div class="modal-header" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-white mb-0">
                                    <i class="fas fa-book me-2"></i>Course Details
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4" style="background: #f8f9fa;">
                                <div class="row g-4">
                                    <div class="col-md-6">
                                        <div class="card h-100" style="border: none; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                                            <div class="card-body p-4">
                                                <h6 class="text-muted mb-3">BASIC INFORMATION</h6>
                                                <div class="mb-3">
                                                    <strong class="text-dark">Course Code:</strong>
                                                    <div class="mt-1">
                                                        <span class="badge bg-primary fs-6 px-3 py-2">${course.courseCode}</span>
                                                    </div>
                                                </div>
                                                <div class="mb-3">
                                                    <strong class="text-dark">Course Name:</strong>
                                                    <p class="mt-1 mb-0 fs-5 text-dark">${course.courseName}</p>
                                                </div>
                                                <div class="mb-3">
                                                    <strong class="text-dark">Credits:</strong>
                                                    <p class="mt-1 mb-0">
                                                        <span class="badge bg-success fs-6 px-3 py-2">${course.credits} Credits</span>
                                                    </p>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="card h-100" style="border: none; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                                            <div class="card-body p-4">
                                                <h6 class="text-muted mb-3">COURSE STATISTICS</h6>
                                                <div class="row text-center mb-3">
                                                    <div class="col-6">
                                                        <div class="p-3" style="background: #e3f2fd; border-radius: 12px;">
                                                            <h3 class="mb-1 text-primary">${course.studentCount}</h3>
                                                            <small class="text-muted">Enrolled Students</small>
                                                        </div>
                                                    </div>
                                                    <div class="col-6">
                                                        <div class="p-3" style="background: #f3e5f5; border-radius: 12px;">
                                                            <h3 class="mb-1 text-secondary">${course.id}</h3>
                                                            <small class="text-muted">Course ID</small>
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="mb-3">
                                                    <strong class="text-dark">Created:</strong>
                                                    <p class="mt-1 mb-0 text-muted">${course.createdAt ? new Date(course.createdAt).toLocaleDateString() : 'Recently'}</p>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="card" style="border: none; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.08);">
                                            <div class="card-body p-4">
                                                <h6 class="text-muted mb-3">DESCRIPTION</h6>
                                                <p class="mb-0 text-dark">${course.description || 'No description available for this course.'}</p>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-outline-primary" onclick="viewCourseStudents(${course.id})" style="border-radius: 8px;">
                                    <i class="fas fa-users me-2"></i>View Students
                                </button>
                                <button type="button" class="btn btn-primary" data-bs-dismiss="modal" style="border-radius: 8px;">
                                    <i class="fas fa-check me-2"></i>Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal
                const existingModal = document.getElementById('courseDetailsModal');
                if (existingModal) existingModal.remove();

                // Add and show modal
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('courseDetailsModal'));
                modal.show();
            }

            function showStudentsModal(courseCode, courseName, students) {
                let studentsHTML = '';
                students.forEach((student, index) => {
                    const enrollmentDate = student.enrollmentDate !== 'N/A' ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A';
                    studentsHTML += `
                    <div class="row align-items-center py-3 border-bottom">
                        <div class="col-md-1 text-center">
                            <span class="badge bg-primary rounded-pill">${index + 1}</span>
                        </div>
                        <div class="col-md-3">
                            <div class="d-flex align-items-center">
                                <div class="rounded-circle me-3" style="width: 40px; height: 40px; background: #e3f2fd; display: flex; align-items: center; justify-content: center;">
                                    <i class="fas fa-user text-primary"></i>
                                </div>
                                <div>
                                    <strong class="text-dark">${student.fullName}</strong>
                                    <br><small class="text-muted">${student.username}</small>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <small class="text-muted">Enrolled</small>
                            <br><span class="text-dark">${enrollmentDate}</span>
                        </div>
                        <div class="col-md-2">
                            <span class="badge bg-success">Active</span>
                        </div>
                        <div class="col-md-3 text-end">
                            <span class="text-muted">Active Student</span>
                        </div>
                    </div>
                `;
                });

                const modalHTML = `
                <div class="modal fade" id="studentsModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-xl modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.15);">
                            <div class="modal-header" style="background: linear-gradient(135deg, #4CAF50 0%, #45a049 100%); border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-white mb-0">
                                    <i class="fas fa-users me-2"></i>Students in ${courseCode}: ${courseName}
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body" style="background: #f8f9fa; max-height: 60vh; overflow-y: auto;">
                                <div class="container-fluid">
                                    <div class="row mb-3">
                                        <div class="col-md-6">
                                            <h6 class="text-muted mb-0">TOTAL STUDENTS: <span class="text-primary">${students.length}</span></h6>
                                        </div>
                                        <div class="col-md-6 text-end">
                                            <!-- Export functionality not implemented -->
                                        </div>
                                    </div>
                                    <hr>
                                    ${studentsHTML}
                                </div>
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-primary" data-bs-dismiss="modal" style="border-radius: 8px;">
                                    <i class="fas fa-check me-2"></i>Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal
                const existingModal = document.getElementById('studentsModal');
                if (existingModal) existingModal.remove();

                // Add and show modal
                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('studentsModal'));
                modal.show();
            }

            function showErrorModal(message) {
                const modalHTML = `
                <div class="modal fade" id="errorModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.15);">
                            <div class="modal-header" style="background: #dc3545; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-white mb-0">
                                    <i class="fas fa-exclamation-triangle me-2"></i>Error
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4 text-center">
                                <i class="fas fa-times-circle text-danger mb-3" style="font-size: 48px;"></i>
                                <p class="mb-0">${message}</p>
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-danger" data-bs-dismiss="modal" style="border-radius: 8px;">
                                    <i class="fas fa-check me-2"></i>OK
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                const existingModal = document.getElementById('errorModal');
                if (existingModal) existingModal.remove();

                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('errorModal'));
                modal.show();
            }

            function showInfoModal(message) {
                const modalHTML = `
                <div class="modal fade" id="infoModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content" style="border-radius: 16px; border: none; box-shadow: 0 10px 40px rgba(0,0,0,0.15);">
                            <div class="modal-header" style="background: #17a2b8; border: none; padding: 24px 32px; border-radius: 16px 16px 0 0;">
                                <h5 class="modal-title fw-bold text-white mb-0">
                                    <i class="fas fa-info-circle me-2"></i>Information
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body p-4 text-center">
                                <i class="fas fa-info-circle text-info mb-3" style="font-size: 48px;"></i>
                                <p class="mb-0">${message}</p>
                            </div>
                            <div class="modal-footer" style="background: #fff; border: none; border-radius: 0 0 16px 16px; padding: 16px 32px;">
                                <button type="button" class="btn btn-info" data-bs-dismiss="modal" style="border-radius: 8px;">
                                    <i class="fas fa-check me-2"></i>OK
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                const existingModal = document.getElementById('infoModal');
                if (existingModal) existingModal.remove();

                document.body.insertAdjacentHTML('beforeend', modalHTML);
                const modal = new bootstrap.Modal(document.getElementById('infoModal'));
                modal.show();
            }

        </script>
        <script src="js/darkMode.js"></script>
    </body>

    </html>