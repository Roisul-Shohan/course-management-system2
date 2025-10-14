<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Teacher Announcements - Course Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="css/styles.css?v=1" rel="stylesheet">
</head>

<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-success">
        <div class="container">
            <a class="navbar-brand" href="#">
                <i class="fas fa-graduation-cap"></i> Course Management System - Teacher
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="teacher.jsp">Dashboard</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="teacher-announcements.jsp">Manage Announcements</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="teacher-schedules.jsp">Manage Schedules</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="teacher-assignments.jsp">Manage Assignments</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="index.jsp">Logout</a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <div class="col-12">
                <h2><i class="fas fa-bullhorn"></i> Manage Announcements</h2>

                <!-- Course Filter -->
                <div class="card mt-3">
                    <div class="card-header">
                        <h5><i class="fas fa-filter"></i> Filter by Course</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <label for="courseFilter" class="form-label">Select Course</label>
                                <select class="form-select" id="courseFilter" onchange="loadAnnouncements()">
                                    <option value="">All Courses</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Previous Announcements -->
                <div class="card mt-3">
                    <div class="card-header">
                        <h5><i class="fas fa-history"></i> Previous Announcements</h5>
                    </div>
                    <div class="card-body">
                        <div id="announcementsList">
                            <!-- Announcements will be loaded here -->
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Load current teacher ID
        async function getCurrentTeacherId() {
            try {
                const response = await fetch('/api/announcements/current');
                if (response.ok) {
                    const data = await response.json();
                    return data.userId;
                }
                throw new Error('Failed to fetch current user');
            } catch (error) {
                console.error('Error fetching current teacher ID:', error);
                return null;
            }
        }


        // Load teacher's courses for filter - SAME AS TEACHER DASHBOARD
        async function loadTeacherCourses() {
            try {
                console.log('🔄 Loading teacher courses from database...');

                const coursesResponse = await fetch('/api/teacher/my-courses');

                let myCourses = [];
                if (coursesResponse.ok) {
                    const coursesResult = await coursesResponse.json();
                    console.log('📚 Courses API response:', coursesResult);
                    if (coursesResult.success) {
                        myCourses = coursesResult.courses;
                    }
                }

                console.log('✅ My courses loaded:', myCourses);
                const select = document.getElementById('courseFilter');
                select.innerHTML = '<option value="">All Courses</option>';

                if (myCourses.length === 0) {
                    select.innerHTML += '<option disabled>No courses assigned</option>';
                } else {
                    myCourses.forEach(course => {
                        const option = document.createElement('option');
                        option.value = course.id;
                        option.textContent = `${course.courseCode}: ${course.courseName}`;
                        select.appendChild(option);
                    });
                }

            } catch (error) {
                console.error('❌ Error loading courses:', error);
                const select = document.getElementById('courseFilter');
                select.innerHTML = '<option value="">Error loading courses</option>';
            }
        }

        // Load previous announcements from database API with course filter
        async function loadAnnouncements() {
            try {
                console.log('🔄 Loading teacher announcements from database...');

                const courseFilter = document.getElementById('courseFilter').value;
                let url = '/api/announcements/';
                if (courseFilter) {
                    url += `?courseId=${courseFilter}`;
                }

                const response = await fetch(url);

                if (!response.ok) {
                    throw new Error('Failed to fetch announcements');
                }

                const result = await response.json();
                let teacherAnnouncements = result.announcements || [];
                console.log('✅ Teacher announcements loaded (before filtering):', teacherAnnouncements);

                // Filter out invalid announcements on client side as well
                teacherAnnouncements = teacherAnnouncements.filter(announcement => {
                    const isValid = announcement.teacherId &&
                        announcement.teacherId !== '0' &&
                        announcement.teacherId !== 0 &&
                        announcement.title &&
                        announcement.title.trim() !== '' &&
                        announcement.teacherName &&
                        announcement.teacherName !== 'Unknown Teacher';

                    if (!isValid) {
                        console.log('🚫 Filtering out invalid teacher announcement:', announcement);
                    }
                    return isValid;
                });

                console.log('✅ Teacher announcements after filtering:', teacherAnnouncements);

                const container = document.getElementById('announcementsList');
                container.innerHTML = '';

                if (!teacherAnnouncements || teacherAnnouncements.length === 0) {
                    container.innerHTML = '<p class="text-muted">No announcements found for selected course.</p>';
                    return;
                }

                teacherAnnouncements.forEach(announcement => {
                    const card = document.createElement('div');
                    card.className = 'card mb-3 shadow-sm';

                    // Format date
                    let formattedDate = 'Date not available';
                    if (announcement.createdDate) {
                        try {
                            let date;
                            // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                            if (Array.isArray(announcement.createdDate) && announcement.createdDate.length >= 3) {
                                date = new Date(
                                    announcement.createdDate[0],
                                    announcement.createdDate[1] - 1, // Month is 0-indexed in JS Date
                                    announcement.createdDate[2],
                                    announcement.createdDate[3] || 0,
                                    announcement.createdDate[4] || 0,
                                    announcement.createdDate[5] || 0
                                );
                            } else {
                                // Handle string format
                                date = new Date(announcement.createdDate);
                            }

                            if (!isNaN(date.getTime())) {
                                // Format date as YYYY-MM-DD
                                const year = date.getFullYear();
                                const month = String(date.getMonth() + 1).padStart(2, '0');
                                const day = String(date.getDate()).padStart(2, '0');

                                // Format time as HH:MMam/pm
                                const hours = date.getHours();
                                const minutes = String(date.getMinutes()).padStart(2, '0');
                                const period = hours >= 12 ? 'pm' : 'am';

                                formattedDate = `${year}-${month}-${day} ${hours}:${minutes}${period}`;
                            }
                        } catch (e) {
                            console.error('Error formatting date:', e);
                        }
                    }

                    card.innerHTML = `
                        <div class="card-header d-flex justify-content-between align-items-center ${announcement.priority === 'high' ? 'bg-danger bg-opacity-10' : 'bg-light'}">
                            <h6 class="mb-0 text-primary">
                                <i class="fas fa-bullhorn me-2"></i>
                                <span class="fw-bold">${announcement.title}</span>
                            </h6>
                            <div>
                                <span class="badge bg-${getPriorityColor(announcement.priority)} rounded-pill">${announcement.priority.toUpperCase()}</span>
                                <span class="badge bg-info rounded-pill ms-1">${announcement.courseName || announcement.courseTitle || 'Course ' + announcement.courseId}</span>
                                <button class="btn btn-sm btn-outline-danger ms-2" onclick="deleteAnnouncement(${announcement.id})" title="Delete Announcement">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </div>
                        </div>
                        <div class="card-body">
                            <p class="card-text">${announcement.content}</p>
                            <div class="d-flex align-items-center mt-3">
                                <div class="bg-light rounded-circle p-2 me-3">
                                    <i class="fas fa-calendar-check text-info"></i>
                                </div>
                                <div>
                                    <h6 class="mb-0 small">${formattedDate}</h6>
                                    <small class="text-muted">Created</small>
                                </div>
                            </div>
                        </div>
                    `;
                    container.appendChild(card);
                });

            } catch (error) {
                console.error('❌ Error loading announcements:', error);
                const container = document.getElementById('announcementsList');
                container.innerHTML = '<p class="text-danger">Error loading announcements.</p>';
            }
        }

        function getPriorityColor(priority) {
            switch (priority) {
                case 'high': return 'danger';
                case 'medium': return 'warning';
                case 'low': return 'secondary';
                default: return 'secondary';
            }
        }


        // Delete announcement function
        async function deleteAnnouncement(announcementId) {
            if (!confirm('Are you sure you want to delete this announcement? This action cannot be undone.')) {
                return;
            }

            try {
                console.log('🗑️ Deleting announcement:', announcementId);

                const response = await fetch(`/api/announcements/${announcementId}`, {
                    method: 'DELETE'
                });

                if (response.ok) {
                    const result = await response.json();
                    console.log('✅ Announcement deleted:', result);

                    if (result.success) {
                        alert('✅ Announcement deleted successfully!');
                        loadAnnouncements(); // Reload the list
                    } else {
                        alert('❌ Failed to delete announcement: ' + result.message);
                    }
                } else {
                    const errorText = await response.text();
                    console.error('❌ Server error:', errorText);
                    alert('❌ Failed to delete announcement: Server error ' + response.status);
                }

            } catch (error) {
                console.error('❌ Error deleting announcement:', error);
                alert('❌ Error deleting announcement: ' + error.message);
            }
        }

        // Load data on page load
        document.addEventListener('DOMContentLoaded', function () {
            loadTeacherCourses();
            loadAnnouncements();
        });
    </script>
    <!-- Success Modal -->
    <div class="modal fade" id="successModal" tabindex="-1" aria-labelledby="successModalLabel" aria-hidden="true"
        style="animation: fadeIn 0.3s ease-out;">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content"
                style="border-radius: 15px; box-shadow: 0 20px 40px rgba(0,0,0,0.2); border: none; background: linear-gradient(135deg, #ffffff 0%, #f8f9ff 100%); overflow: hidden;">
                <div class="modal-header"
                    style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); border-radius: 15px 15px 0 0; border-bottom: none; color: white; padding: 1.5rem; display: flex; align-items: center; justify-content: space-between;">
                    <h5 class="modal-title mb-0" id="successModalLabel"
                        style="font-weight: 700; font-size: 1.25rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-check-circle" style="font-size: 1.5rem; color: #fff;"></i> Success!
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"
                        style="opacity: 0.8;"></button>
                </div>
                <div class="modal-body"
                    style="padding: 2rem; text-align: center; color: #374151; font-size: 1.1rem; line-height: 1.6; background: #f8fafc;">
                    <div id="successMessage" class="text-center">
                        <!-- Dynamic message will be inserted here -->
                    </div>
                </div>
                <div class="modal-footer"
                    style="border-top: none; padding: 1rem 2rem 2rem; justify-content: center; background: #f8fafc;">
                    <button type="button" class="btn btn-success" data-bs-dismiss="modal"
                        style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); border: none; padding: 0.75rem 2rem; font-weight: 600; border-radius: 50px; transition: all 0.3s ease; box-shadow: 0 4px 15px rgba(16,185,129,0.3); color: white;">
                        <i class="fas fa-thumbs-up me-2"></i> OK
                    </button>
                </div>
            </div>
        </div>
    </div>

    <style>
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-20px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .dark-mode #successModal .modal-content {
            background: linear-gradient(135deg, #1a1a1a 0%, #2d3748 100%);
        }

        .dark-mode #successModal .modal-header {
            background: linear-gradient(135deg, #059669 0%, #047857 100%);
        }

        .dark-mode #successModal .modal-body {
            color: #ffffff;
            background: #2d3748;
        }

        .dark-mode #successModal .modal-footer {
            background: #2d3748;
        }

        .dark-mode #successModal .btn-success {
            background: linear-gradient(135deg, #059669 0%, #047857 100%);
            box-shadow: 0 4px 15px rgba(16, 185, 129, 0.3);
        }

        .dark-mode #successModal .btn-success:hover {
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.4);
            transform: translateY(-2px);
        }

        #successModal .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(16, 185, 129, 0.4);
        }

        #successModal .modal-body i {
            font-size: 1.5rem;
            margin-right: 0.5rem;
            color: #10b981;
        }
    </style>
</body>

</html>