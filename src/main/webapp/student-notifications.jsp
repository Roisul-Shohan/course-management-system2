<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Student Notifications - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body>
        <nav class="navbar navbar-expand-lg navbar-dark bg-info">
            <div class="container">
                <a class="navbar-brand" href="#">
                    <i class="fas fa-graduation-cap"></i> Course Management System - Student
                </a>
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav ms-auto">
                        <li class="nav-item">
                            <a class="nav-link" href="student.jsp">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="student-notifications.jsp">Notifications</a>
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
                    <h2><i class="fas fa-bell"></i> Course Announcements & Notifications</h2>

                    <!-- Enrolled Courses -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-book"></i> My Enrolled Courses</h5>
                        </div>
                        <div class="card-body">
                            <div id="enrolledCourses">
                                <!-- Enrolled courses will be loaded here -->
                            </div>
                        </div>
                    </div>

                    <!-- Recent Announcements -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-bullhorn"></i> Recent Announcements</h5>
                        </div>
                        <div class="card-body">
                            <div id="announcementsList">
                                <!-- Announcements will be loaded here -->
                            </div>
                        </div>
                    </div>

                    <!-- Course Enrollment -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-plus-circle"></i> Enroll in New Course</h5>
                        </div>
                        <div class="card-body">
                            <form id="enrollmentForm">
                                <div class="row">
                                    <div class="col-md-8">
                                        <label for="availableCourses" class="form-label">Available Courses</label>
                                        <select class="form-select" id="availableCourses" required>
                                            <option value="">Choose a course to enroll...</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label">&nbsp;</label>
                                        <button type="submit" class="btn btn-info d-block w-100">
                                            <i class="fas fa-user-plus"></i> Enroll
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            const studentId = '2'; // In real app, get from session

            // Load enrolled courses
            function loadEnrolledCourses() {
                fetch(`/api/courses/student?studentId=${studentId}`)
                    .then(response => response.json())
                    .then(courses => {
                        const container = document.getElementById('enrolledCourses');
                        container.innerHTML = '';

                        if (courses.length === 0) {
                            container.innerHTML = '<p class="text-muted">You are not enrolled in any courses yet.</p>';
                            return;
                        }

                        courses.forEach(course => {
                            const card = document.createElement('div');
                            card.className = 'card mb-2';
                            card.innerHTML = `
                            <div class="card-body">
                                <h6 class="card-title">${course.courseCode} - ${course.courseName}</h6>
                                <p class="card-text">${course.description}</p>
                                <small class="text-muted">
                                    <i class="fas fa-user"></i> Teacher: ${course.teacherName || 'Not assigned'}
                                    <i class="fas fa-users ms-3"></i> Students: ${course.enrolledStudents.length}/${course.maxStudents}
                                </small>
                            </div>
                        `;
                            container.appendChild(card);
                        });
                    })
                    .catch(error => console.error('Error loading enrolled courses:', error));
            }

            // Load available courses for enrollment
            function loadAvailableCourses() {
                fetch('/api/courses/all')
                    .then(response => response.json())
                    .then(courses => {
                        const select = document.getElementById('availableCourses');
                        select.innerHTML = '<option value="">Choose a course to enroll...</option>';

                        courses.forEach(course => {
                            // Check if student is already enrolled
                            if (!course.enrolledStudents.includes(studentId) &&
                                course.enrolledStudents.length < course.maxStudents) {
                                const option = document.createElement('option');
                                option.value = course.id;
                                option.textContent = `${course.courseCode} - ${course.courseName} (${course.enrolledStudents.length}/${course.maxStudents})`;
                                select.appendChild(option);
                            }
                        });
                    })
                    .catch(error => console.error('Error loading available courses:', error));
            }

            // Load announcements for enrolled courses
            function loadAnnouncements() {
                // First get enrolled courses, then get announcements for each
                fetch(`/api/courses/student?studentId=${studentId}`)
                    .then(response => response.json())
                    .then(courses => {
                        const container = document.getElementById('announcementsList');
                        container.innerHTML = '';

                        if (courses.length === 0) {
                            container.innerHTML = '<p class="text-muted">No announcements. Enroll in courses to receive announcements.</p>';
                            return;
                        }

                        let allAnnouncements = [];
                        let coursesProcessed = 0;

                        courses.forEach(course => {
                            fetch(`/api/announcements/course?courseId=${course.id}`)
                                .then(response => response.json())
                                .then(announcements => {
                                    allAnnouncements = allAnnouncements.concat(announcements);
                                    coursesProcessed++;

                                    if (coursesProcessed === courses.length) {
                                        // Sort by date (newest first)
                                        allAnnouncements.sort((a, b) => new Date(b.createdDate) - new Date(a.createdDate));

                                        if (allAnnouncements.length === 0) {
                                            container.innerHTML = '<p class="text-muted">No announcements yet.</p>';
                                            return;
                                        }

                                        allAnnouncements.forEach(announcement => {
                                            const card = document.createElement('div');
                                            card.className = 'card mb-3';
                                            card.innerHTML = `
                                            <div class="card-header d-flex justify-content-between align-items-center">
                                                <h6 class="mb-0">${announcement.title}</h6>
                                                <div>
                                                    <span class="badge bg-${getPriorityColor(announcement.priority)}">${announcement.priority}</span>
                                                    <span class="badge bg-info">${announcement.courseName}</span>
                                                </div>
                                            </div>
                                            <div class="card-body">
                                                <p class="card-text">${announcement.content}</p>
                                                <small class="text-muted">
                                                    <i class="fas fa-user"></i> ${announcement.teacherName}
                                                    <i class="fas fa-clock ms-3"></i> ${new Date(announcement.createdDate).toLocaleString()}
                                                </small>
                                            </div>
                                        `;
                                            container.appendChild(card);
                                        });
                                    }
                                })
                                .catch(error => console.error('Error loading announcements:', error));
                        });
                    })
                    .catch(error => console.error('Error loading courses for announcements:', error));
            }

            function getPriorityColor(priority) {
                switch (priority) {
                    case 'high': return 'danger';
                    case 'medium': return 'warning';
                    case 'low': return 'secondary';
                    default: return 'secondary';
                }
            }

            // Enrollment form
            document.getElementById('enrollmentForm').addEventListener('submit', function (e) {
                e.preventDefault();

                const courseId = document.getElementById('availableCourses').value;

                if (!courseId) {
                    alert('Please select a course');
                    return;
                }

                const formData = new FormData();
                formData.append('courseId', courseId);
                formData.append('studentId', studentId);

                fetch('/api/courses/enroll', {
                    method: 'POST',
                    body: formData
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert(data.message);
                            document.getElementById('enrollmentForm').reset();
                            loadEnrolledCourses();
                            loadAvailableCourses();
                            loadAnnouncements();
                        } else {
                            alert(data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to enroll in course');
                    });
            });

            // Load data on page load
            document.addEventListener('DOMContentLoaded', function () {
                loadEnrolledCourses();
                loadAvailableCourses();
                loadAnnouncements();
            });
        </script>
    </body>

    </html>