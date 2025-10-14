<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Assignments - Course Management System</title>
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
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="teacher.jsp">Dashboard</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="teacher-announcements.jsp">Manage Announcements</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="teacher-schedules.jsp">Manage Schedules</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="teacher-assignments.jsp">Manage Assignments</a>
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
                <h2><i class="fas fa-tasks"></i> Manage Assignments</h2>

                <!-- Course Filter -->
                <div class="card mt-3">
                    <div class="card-header">
                        <h5><i class="fas fa-filter"></i> Filter by Course</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6">
                                <label for="courseFilter" class="form-label">Select Course</label>
                                <select class="form-select" id="courseFilter" onchange="loadAssignments()">
                                    <option value="">All Courses</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Previous Assignments -->
                <div class="card mt-3">
                    <div class="card-header">
                        <h5><i class="fas fa-history"></i> My Assignments</h5>
                    </div>
                    <div class="card-body">
                        <div id="assignmentsList">
                            <!-- Assignments will be loaded here -->
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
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

        // Load teacher's assignments with course filter
        async function loadAssignments() {
            try {
                console.log('🔄 Loading teacher assignments...');

                const courseFilter = document.getElementById('courseFilter').value;
                let url = '/api/assignments/';
                if (courseFilter) {
                    url += `?courseId=${courseFilter}`;
                }

                const response = await fetch(url);

                if (!response.ok) {
                    throw new Error('Failed to fetch assignments');
                }

                const result = await response.json();
                const assignments = result.assignments || [];
                console.log('✅ Teacher assignments loaded:', assignments);

                const container = document.getElementById('assignmentsList');
                container.innerHTML = '';

                if (!assignments || assignments.length === 0) {
                    container.innerHTML = '<p class="text-muted">No assignments found for selected course.</p>';
                    return;
                }

                assignments.forEach(assignment => {
                    const card = document.createElement('div');
                    card.className = 'card mb-3 shadow-sm';

                    // Format due date
                    let formattedDueDate = 'No due date';
                    let isOverdue = false;

                    if (assignment.dueDate) {
                        try {
                            let dueDate;
                            // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                            if (Array.isArray(assignment.dueDate) && assignment.dueDate.length >= 3) {
                                dueDate = new Date(
                                    assignment.dueDate[0],
                                    assignment.dueDate[1] - 1, // Month is 0-indexed in JS Date
                                    assignment.dueDate[2],
                                    assignment.dueDate[3] || 0,
                                    assignment.dueDate[4] || 0,
                                    assignment.dueDate[5] || 0
                                );
                            } else {
                                // Handle string format
                                dueDate = new Date(assignment.dueDate);
                            }

                            if (!isNaN(dueDate.getTime())) {
                                isOverdue = dueDate < new Date();

                                // Format date as YYYY-MM-DD
                                const year = dueDate.getFullYear();
                                const month = String(dueDate.getMonth() + 1).padStart(2, '0');
                                const day = String(dueDate.getDate()).padStart(2, '0');

                                // Format time as HH:MMam/pm
                                const hours = dueDate.getHours();
                                const minutes = String(dueDate.getMinutes()).padStart(2, '0');
                                const period = hours >= 12 ? 'pm' : 'am';

                                formattedDueDate = `${year}-${month}-${day} ${hours}:${minutes}${period}`;
                            }
                        } catch (e) {
                            console.error('Error formatting due date:', e);
                        }
                    }

                    card.innerHTML = `
                        <div class="card-header d-flex justify-content-between align-items-center ${isOverdue ? 'bg-danger bg-opacity-10' : 'bg-light'}">
                            <h6 class="mb-0 text-primary">
                                <i class="fas fa-tasks me-2"></i>
                                <span class="fw-bold">${assignment.title}</span>
                            </h6>
                            <div>
                                <span class="badge bg-info rounded-pill">${assignment.courseName || 'Course ' + assignment.courseId}</span>
                                <span class="badge bg-${isOverdue ? 'danger' : 'success'} rounded-pill">${isOverdue ? 'Overdue' : 'Active'}</span>
                                <span class="badge bg-secondary rounded-pill">${assignment.maxPoints} pts</span>
                                <button class="btn btn-sm btn-outline-danger ms-2" onclick="deleteAssignment(${assignment.id})" title="Delete Assignment">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </div>
                        </div>
                        <div class="card-body">
                            <p class="card-text">${assignment.description}</p>
                            <div class="d-flex flex-wrap mt-3">
                                <div class="d-flex align-items-center me-4 mb-2">
                                    <div class="bg-light rounded-circle p-2 me-2">
                                        <i class="fas fa-calendar-alt ${isOverdue ? 'text-danger' : 'text-success'}"></i>
                                    </div>
                                    <div>
                                        <h6 class="mb-0 small ${isOverdue ? 'text-danger' : ''}">${formattedDueDate}</h6>
                                        <small class="text-muted">Due Date</small>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center mb-2">
                                    <div class="bg-light rounded-circle p-2 me-2">
                                        <i class="fas fa-upload text-primary"></i>
                                    </div>
                                    <div>
                                        <h6 class="mb-0 small">${assignment.submissionType || 'Online'}</h6>
                                        <small class="text-muted">Submission Type</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    `;
                    container.appendChild(card);
                });

            } catch (error) {
                console.error('❌ Error loading assignments:', error);
                const container = document.getElementById('assignmentsList');
                container.innerHTML = '<p class="text-danger">Error loading assignments.</p>';
            }
        }

        // Delete assignment function
        async function deleteAssignment(assignmentId) {
            if (!confirm('Are you sure you want to delete this assignment? This action cannot be undone and will affect all student submissions.')) {
                return;
            }

            try {
                console.log('🗑️ Deleting assignment:', assignmentId);

                const response = await fetch(`/api/assignments/${assignmentId}`, {
                    method: 'DELETE'
                });

                if (response.ok) {
                    const result = await response.json();
                    console.log('✅ Assignment deleted:', result);

                    if (result.success) {
                        alert('✅ Assignment deleted successfully!');
                        loadAssignments(); // Reload the list
                    } else {
                        alert('❌ Failed to delete assignment: ' + result.message);
                    }
                } else {
                    const errorText = await response.text();
                    console.error('❌ Server error:', errorText);
                    alert('❌ Failed to delete assignment: Server error ' + response.status);
                }

            } catch (error) {
                console.error('❌ Error deleting assignment:', error);
                alert('❌ Error deleting assignment: ' + error.message);
            }
        }


        // Load data on page load
        document.addEventListener('DOMContentLoaded', function () {
            loadTeacherCourses();
            loadAssignments();
        });
    </script>
</body>

</html>