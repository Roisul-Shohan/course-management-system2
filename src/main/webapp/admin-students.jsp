<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>

    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Student Management - Admin Dashboard</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
        <style>
            .course-card {
                transition: all 0.3s ease;
                border: none;
                box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            }

            .course-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 5px 20px rgba(0, 0, 0, 0.15);
            }

            .student-card {
                border-left: 4px solid #28a745;
                transition: all 0.2s ease;
            }

            .student-card:hover {
                background-color: #f8f9fa;
                transform: translateX(5px);
            }

            .course-header {
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            }

            .stats-card {
                border-radius: 15px;
                overflow: hidden;
            }

            .student-avatar {
                width: 40px;
                height: 40px;
                border-radius: 50%;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                display: flex;
                align-items: center;
                justify-content: center;
                color: white;
                font-weight: bold;
            }
        </style>
    </head>

    <body class="bg-light">
        <!-- Navigation -->
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="admin.jsp">
                    <i class="fas fa-graduation-cap me-2"></i>Course Management System
                </a>
                <span class="navbar-text">Admin - Student Management</span>
                <div class="navbar-nav ms-auto">
                    <a class="nav-link" href="admin.jsp">
                        <i class="fas fa-arrow-left me-1"></i>Back to Dashboard
                    </a>
                    <a class="nav-link" href="index.jsp">
                        <i class="fas fa-sign-out-alt me-1"></i>Logout
                    </a>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <!-- Page Header -->
            <div class="row mb-4">
                <div class="col-md-12">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <h2><i class="fas fa-users-cog me-2"></i>Student Management</h2>
                            <p class="text-muted">Manage enrolled students across all courses</p>
                        </div>
                        <div>
                            <button class="btn btn-primary" onclick="refreshData()">
                                <i class="fas fa-sync-alt me-1"></i>Refresh Data
                            </button>
                            <button class="btn btn-success" onclick="exportAllStudents()">
                                <i class="fas fa-download me-1"></i>Export All
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Statistics Cards -->
            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card stats-card bg-primary text-white">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <h6 class="card-title">Total Courses</h6>
                                    <h3 id="totalCourses">0</h3>
                                </div>
                                <div class="align-self-center">
                                    <i class="fas fa-book fa-2x"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card bg-success text-white">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <h6 class="card-title">Total Students</h6>
                                    <h3 id="totalEnrolledStudents">0</h3>
                                </div>
                                <div class="align-self-center">
                                    <i class="fas fa-user-graduate fa-2x"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card bg-info text-white">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <h6 class="card-title">Active Enrollments</h6>
                                    <h3 id="activeEnrollments">0</h3>
                                </div>
                                <div class="align-self-center">
                                    <i class="fas fa-chart-line fa-2x"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card bg-warning text-white">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <h6 class="card-title">Average per Course</h6>
                                    <h3 id="averagePerCourse">0</h3>
                                </div>
                                <div class="align-self-center">
                                    <i class="fas fa-calculator fa-2x"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Course Selection Filter -->
            <div class="row mb-4">
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-body">
                            <h6><i class="fas fa-filter me-2"></i>Filter by Course</h6>
                            <select id="courseFilter" class="form-select" onchange="filterByCourse()">
                                <option value="">All Courses</option>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="card">
                        <div class="card-body">
                            <h6><i class="fas fa-search me-2"></i>Search Students</h6>
                            <input type="text" id="studentSearch" class="form-control"
                                placeholder="Search by name or username..." oninput="searchStudents()">
                        </div>
                    </div>
                </div>
            </div>

            <!-- Courses and Students Display -->
            <div class="row">
                <div class="col-md-12">
                    <div id="coursesContainer">
                        <div class="text-center py-5">
                            <div class="spinner-border text-primary" role="status">
                                <span class="visually-hidden">Loading...</span>
                            </div>
                            <p class="mt-2">Loading courses and students...</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            let coursesData = [];
            let filteredData = [];

            document.addEventListener('DOMContentLoaded', function () {
                loadCoursesAndStudents();
            });

            async function loadCoursesAndStudents() {
                try {
                    showLoading();

                    // Load all courses
                    const coursesResponse = await fetch('/api/courses/all');
                    if (!coursesResponse.ok) throw new Error('Failed to load courses');

                    const courses = await coursesResponse.json();
                    console.log('Loaded courses:', courses);

                    // Load detailed student data for each course
                    const coursesWithStudents = await Promise.all(
                        courses.map(async (course) => {
                            try {
                                const studentsResponse = await fetch(`/api/teacher/course-students?courseId=${course.id}`);
                                if (studentsResponse.ok) {
                                    const studentsResult = await studentsResponse.json();
                                    course.students = studentsResult.success ? studentsResult.students : [];
                                } else {
                                    course.students = [];
                                }
                                return course;
                            } catch (error) {
                                console.error(`Error loading students for course ${course.id}:`, error);
                                course.students = [];
                                return course;
                            }
                        })
                    );

                    coursesData = coursesWithStudents;
                    filteredData = coursesWithStudents;

                    updateStatistics();
                    populateCourseFilter();
                    displayCourses();

                } catch (error) {
                    console.error('Error loading data:', error);
                    showError('Failed to load courses and students. Please refresh the page.');
                }
            }

            function showLoading() {
                document.getElementById('coursesContainer').innerHTML = `
                <div class="text-center py-5">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Loading...</span>
                    </div>
                    <p class="mt-2">Loading courses and students...</p>
                </div>
            `;
            }

            function showError(message) {
                document.getElementById('coursesContainer').innerHTML = `
                <div class="alert alert-danger text-center">
                    <i class="fas fa-exclamation-triangle me-2"></i>${message}
                </div>
            `;
            }

            function updateStatistics() {
                const totalCourses = coursesData.length;
                const totalStudents = coursesData.reduce((sum, course) => sum + (course.students ? course.students.length : 0), 0);
                const activeEnrollments = totalStudents; // All loaded students are active
                const averagePerCourse = totalCourses > 0 ? Math.round(totalStudents / totalCourses * 10) / 10 : 0;

                document.getElementById('totalCourses').textContent = totalCourses;
                document.getElementById('totalEnrolledStudents').textContent = totalStudents;
                document.getElementById('activeEnrollments').textContent = activeEnrollments;
                document.getElementById('averagePerCourse').textContent = averagePerCourse;
            }

            function populateCourseFilter() {
                const select = document.getElementById('courseFilter');
                select.innerHTML = '<option value="">All Courses</option>';

                coursesData.forEach(course => {
                    const option = document.createElement('option');
                    option.value = course.id;
                    option.textContent = `${course.courseCode} - ${course.courseName} (${course.students ? course.students.length : 0} students)`;
                    select.appendChild(option);
                });
            }

            function displayCourses() {
                const container = document.getElementById('coursesContainer');

                if (filteredData.length === 0) {
                    container.innerHTML = `
                    <div class="text-center py-5">
                        <i class="fas fa-search fa-3x text-muted mb-3"></i>
                        <h4>No courses found</h4>
                        <p class="text-muted">No courses match your current filter criteria.</p>
                    </div>
                `;
                    return;
                }

                let html = '';

                filteredData.forEach(course => {
                    const studentCount = course.students ? course.students.length : 0;

                    html += `
                    <div class="card course-card mb-4">
                        <div class="card-header course-header text-white">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <h5 class="mb-0">
                                        <i class="fas fa-book me-2"></i>
                                        ${course.courseCode} - ${course.courseName}
                                    </h5>
                                    <small>Teacher: ${course.teacherName || 'TBA'} | Credits: ${course.credits}</small>
                                </div>
                                <div class="text-end">
                                    <span class="badge rounded-pill" style="background: linear-gradient(135deg, #007bff, #0056b3); color: white; font-size: 1rem; padding: 8px 15px; border: 2px solid rgba(255,255,255,0.2); box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
                                        <i class="fas fa-users me-1"></i>${studentCount} Student${studentCount !== 1 ? 's' : ''}
                                    </span>
                                </div>
                            </div>
                        </div>
                        <div class="card-body">
                            ${studentCount > 0 ? generateStudentsList(course.students, course.id) : generateNoStudentsMessage()}
                        </div>
                    </div>
                `;
                });

                container.innerHTML = html;
            }

            function generateStudentsList(students, courseId) {
                if (!students || students.length === 0) {
                    return generateNoStudentsMessage();
                }

                let html = '<div class="row">';

                students.forEach((student, index) => {
                    const initials = (student.fullName || 'UN').split(' ').map(n => n[0]).join('').toUpperCase();
                    const enrollmentDate = student.enrollmentDate ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A';

                    html += `
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card student-card h-100">
                            <div class="card-body p-3">
                                <div class="d-flex align-items-center">
                                    <div class="student-avatar me-3">
                                        ${initials}
                                    </div>
                                    <div class="flex-grow-1">
                                        <h6 class="mb-1">${student.fullName || 'Unknown'}</h6>
                                        <small class="text-muted">
                                            <i class="fas fa-user me-1"></i>${student.username || 'N/A'}
                                        </small><br>
                                        <small class="text-muted">
                                            <i class="fas fa-calendar me-1"></i>Enrolled: ${enrollmentDate}
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                `;
                });

                html += '</div>';


                return html;
            }

            function generateNoStudentsMessage() {
                return `
                <div class="text-center py-4">
                    <i class="fas fa-user-slash fa-2x text-muted mb-2"></i>
                    <h6 class="text-muted">No students enrolled</h6>
                    <small class="text-muted">This course has no enrolled students yet.</small>
                </div>
            `;
            }

            function filterByCourse() {
                const selectedCourseId = document.getElementById('courseFilter').value;

                if (selectedCourseId === '') {
                    filteredData = coursesData;
                } else {
                    filteredData = coursesData.filter(course => course.id == selectedCourseId);
                }

                displayCourses();
            }

            function searchStudents() {
                const searchTerm = document.getElementById('studentSearch').value.toLowerCase();

                if (searchTerm === '') {
                    filteredData = coursesData;
                } else {
                    filteredData = coursesData.map(course => {
                        const filteredStudents = course.students ? course.students.filter(student =>
                            (student.fullName && student.fullName.toLowerCase().includes(searchTerm)) ||
                            (student.username && student.username.toLowerCase().includes(searchTerm))
                        ) : [];

                        return {
                            ...course,
                            students: filteredStudents
                        };
                    }).filter(course => course.students.length > 0);
                }

                displayCourses();
            }

            function refreshData() {
                loadCoursesAndStudents();
            }

            function exportAllStudents() {
                const allStudents = [];
                coursesData.forEach(course => {
                    if (course.students) {
                        course.students.forEach(student => {
                            allStudents.push({
                                course: `${course.courseCode} - ${course.courseName}`,
                                teacher: course.teacherName || 'TBA',
                                studentName: student.fullName || 'Unknown',
                                username: student.username || 'N/A',
                                enrollmentDate: student.enrollmentDate ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A'
                            });
                        });
                    }
                });

                if (allStudents.length === 0) {
                    alert('No students to export');
                    return;
                }

                let csvContent = 'Course,Teacher,Student Name,Username,Enrollment Date\n';
                allStudents.forEach(student => {
                    csvContent += `"${student.course}","${student.teacher}","${student.studentName}","${student.username}","${student.enrollmentDate}"\n`;
                });

                const blob = new Blob([csvContent], { type: 'text/csv' });
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = 'all_students_report.csv';
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                window.URL.revokeObjectURL(url);

                alert('Student report exported successfully!');
            }

            function exportCourseStudents(courseId) {
                const course = coursesData.find(c => c.id == courseId);
                if (!course || !course.students || course.students.length === 0) {
                    alert('No students to export for this course');
                    return;
                }

                let csvContent = `Course: ${course.courseCode} - ${course.courseName}\n`;
                csvContent += `Teacher: ${course.teacherName || 'TBA'}\n`;
                csvContent += `Total Students: ${course.students.length}\n\n`;
                csvContent += 'Student Name,Username,Enrollment Date\n';

                course.students.forEach(student => {
                    const enrollmentDate = student.enrollmentDate ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A';
                    csvContent += `"${student.fullName || 'Unknown'}","${student.username || 'N/A'}","${enrollmentDate}"\n`;
                });

                const blob = new Blob([csvContent], { type: 'text/csv' });
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `${course.courseCode}_students.csv`;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                window.URL.revokeObjectURL(url);

                alert(`Students exported for ${course.courseCode}!`);
            }

        </script>
    </body>

    </html>