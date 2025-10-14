<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Panel - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body>
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="#">
                    <i class="fas fa-graduation-cap"></i> Course Management System - Admin
                </a>
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav ms-auto">
                        <li class="nav-item">
                            <a class="nav-link" href="admin.jsp">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="email-verification.jsp">User Management</a>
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
                    <h2><i class="fas fa-users"></i> User Management</h2>

                    <!-- Pending Users Tab -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-clock"></i> Pending Email Verified Users</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>Full Name</th>
                                            <th>Email</th>
                                            <th>Username</th>
                                            <th>Role</th>
                                            <th>Department</th>
                                            <th>Registration Date</th>
                                            <th>Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody id="pendingUsersTable">
                                        <!-- Pending users will be loaded here -->
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- All Users Tab -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-list"></i> All Users</h5>
                        </div>
                        <div class="card-body">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>Full Name</th>
                                            <th>Email</th>
                                            <th>Username</th>
                                            <th>Role</th>
                                            <th>Status</th>
                                            <th>Email Verified</th>
                                            <th>Approved By</th>
                                        </tr>
                                    </thead>
                                    <tbody id="allUsersTable">
                                        <!-- All users will be loaded here -->
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Course Assignment Section -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-chalkboard-teacher"></i> Assign Teachers to Courses</h5>
                        </div>
                        <div class="card-body">
                            <form id="assignTeacherForm">
                                <div class="row">
                                    <div class="col-md-6">
                                        <label for="courseSelect" class="form-label">Select Course</label>
                                        <select class="form-select" id="courseSelect" required>
                                            <option value="">Choose a course...</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label for="teacherSelect" class="form-label">Select Teacher</label>
                                        <select class="form-select" id="teacherSelect" required>
                                            <option value="">Choose a teacher...</option>
                                        </select>
                                    </div>
                                </div>
                                <button type="submit" class="btn btn-primary mt-3">
                                    <i class="fas fa-user-plus"></i> Assign Teacher
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            // Load pending users
            function loadPendingUsers() {
                fetch('/api/admin/pending-users')
                    .then(response => response.json())
                    .then(users => {
                        const tbody = document.getElementById('pendingUsersTable');
                        tbody.innerHTML = '';

                        users.forEach(user => {
                            const row = document.createElement('tr');
                            row.innerHTML = `
                            <td>${user.fullName}</td>
                            <td>${user.email}</td>
                            <td>${user.username}</td>
                            <td><span class="badge bg-info">${user.role}</span></td>
                            <td>${user.department}</td>
                            <td>${new Date(user.registrationDate).toLocaleDateString()}</td>
                            <td>
                                <button class="btn btn-success btn-sm" onclick="approveUser('${user.id}')">
                                    <i class="fas fa-check"></i> Approve
                                </button>
                                <button class="btn btn-danger btn-sm" onclick="rejectUser('${user.id}')">
                                    <i class="fas fa-times"></i> Reject
                                </button>
                            </td>
                        `;
                            tbody.appendChild(row);
                        });
                    })
                    .catch(error => console.error('Error loading pending users:', error));
            }

            // Load all users
            function loadAllUsers() {
                fetch('/api/admin/all-users')
                    .then(response => response.json())
                    .then(users => {
                        const tbody = document.getElementById('allUsersTable');
                        tbody.innerHTML = '';

                        users.forEach(user => {
                            const row = document.createElement('tr');
                            row.innerHTML = `
                            <td>${user.fullName}</td>
                            <td>${user.email}</td>
                            <td>${user.username}</td>
                            <td><span class="badge bg-info">${user.role}</span></td>
                            <td><span class="badge bg-${getStatusColor(user.status)}">${user.status}</span></td>
                            <td><span class="badge bg-${user.emailVerified ? 'success' : 'warning'}">${user.emailVerified ? 'Yes' : 'No'}</span></td>
                            <td>${user.approvedBy || 'N/A'}</td>
                        `;
                            tbody.appendChild(row);
                        });
                    })
                    .catch(error => console.error('Error loading all users:', error));
            }

            // Load teachers and courses for assignment
            function loadTeachersAndCourses() {
                // Load teachers
                fetch('/api/admin/teachers')
                    .then(response => response.json())
                    .then(teachers => {
                        const select = document.getElementById('teacherSelect');
                        select.innerHTML = '<option value="">Choose a teacher...</option>';

                        teachers.filter(t => t.status === 'approved').forEach(teacher => {
                            const option = document.createElement('option');
                            option.value = teacher.id;
                            option.textContent = `${teacher.fullName} (${teacher.username})`;
                            select.appendChild(option);
                        });
                    })
                    .catch(error => console.error('Error loading teachers:', error));

                // Load courses
                fetch('/api/courses/all')
                    .then(response => response.json())
                    .then(courses => {
                        const select = document.getElementById('courseSelect');
                        select.innerHTML = '<option value="">Choose a course...</option>';

                        courses.forEach(course => {
                            const option = document.createElement('option');
                            option.value = course.id;
                            option.textContent = `${course.courseCode} - ${course.courseName}`;
                            select.appendChild(option);
                        });
                    })
                    .catch(error => console.error('Error loading courses:', error));
            }

            function getStatusColor(status) {
                switch (status) {
                    case 'approved': return 'success';
                    case 'pending': return 'warning';
                    case 'rejected': return 'danger';
                    default: return 'secondary';
                }
            }

            function approveUser(userId) {
                const adminUsername = 'admin'; // In real app, get from session

                const formData = new FormData();
                formData.append('userId', userId);
                formData.append('adminUsername', adminUsername);

                fetch('/api/admin/approve-user', {
                    method: 'POST',
                    body: formData
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert(data.message);
                            loadPendingUsers();
                            loadAllUsers();
                        } else {
                            alert(data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to approve user');
                    });
            }

            function rejectUser(userId) {
                if (!confirm('Are you sure you want to reject this user?')) return;

                const formData = new FormData();
                formData.append('userId', userId);

                fetch('/api/admin/reject-user', {
                    method: 'POST',
                    body: formData
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert(data.message);
                            loadPendingUsers();
                            loadAllUsers();
                        } else {
                            alert(data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to reject user');
                    });
            }

            // Assign teacher form
            document.getElementById('assignTeacherForm').addEventListener('submit', function (e) {
                e.preventDefault();

                const courseId = document.getElementById('courseSelect').value;
                const teacherId = document.getElementById('teacherSelect').value;

                if (!courseId || !teacherId) {
                    alert('Please select both course and teacher');
                    return;
                }

                const formData = new FormData();
                formData.append('courseId', courseId);
                formData.append('teacherId', teacherId);

                fetch('/api/admin/assign-teacher', {
                    method: 'POST',
                    body: formData
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert(data.message);
                            document.getElementById('assignTeacherForm').reset();
                        } else {
                            alert(data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to assign teacher');
                    });
            });

            // Load data on page load
            document.addEventListener('DOMContentLoaded', function () {
                loadPendingUsers();
                loadAllUsers();
                loadTeachersAndCourses();
            });
        </script>
    </body>

    </html>