<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Class Schedules - Course Management System</title>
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
                            <a class="nav-link active" href="teacher-schedules.jsp">Manage Schedules</a>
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
                    <h2><i class="fas fa-calendar-alt"></i> Manage Schedules</h2>

                    <!-- Course Filter -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-filter"></i> Filter by Course</h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <label for="courseFilter" class="form-label">Select Course</label>
                                    <select class="form-select" id="courseFilter" onchange="loadSchedules()">
                                        <option value="">All Courses</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Previous Schedules -->
                    <div class="card mt-3">
                        <div class="card-header">
                            <h5><i class="fas fa-history"></i> My Class Schedules</h5>
                        </div>
                        <div class="card-body">
                            <div id="schedulesList">
                                <!-- Schedules will be loaded here -->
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

            // Load teacher's class schedules with course filter
            async function loadSchedules() {
                try {
                    console.log('🔄 Loading teacher schedules from database...');

                    const courseFilter = document.getElementById('courseFilter').value;
                    let url = '/api/schedules/';
                    if (courseFilter) {
                        url += `?courseId=${courseFilter}`;
                    }

                    const response = await fetch(url);

                    if (!response.ok) {
                        throw new Error('Failed to fetch schedules');
                    }

                    const result = await response.json();
                    const schedules = result.schedules || [];
                    console.log('✅ Teacher schedules loaded:', schedules);

                    const container = document.getElementById('schedulesList');
                    container.innerHTML = '';

                    if (!schedules || schedules.length === 0) {
                        container.innerHTML = '<p class="text-muted">No schedules found for selected course.</p>';
                        return;
                    }

                    schedules.forEach(schedule => {
                        console.log('📅 Processing schedule:', schedule);
                        const card = document.createElement('div');
                        card.className = 'card mb-3 shadow-sm';

                        // Format time for better display
                        let formattedStartTime = schedule.startTime;
                        let formattedEndTime = schedule.endTime;

                        console.log('🕐 Original start time:', schedule.startTime, typeof schedule.startTime);
                        console.log('🕐 Original end time:', schedule.endTime, typeof schedule.endTime);

                        try {
                            // Format to 24-hour with am/pm (like 16:36 pm)
                            if (schedule.startTime) {
                                let hour, minute;

                                // Handle LocalTime array format [hour, minute]
                                if (Array.isArray(schedule.startTime) && schedule.startTime.length >= 2) {
                                    hour = String(schedule.startTime[0]).padStart(2, '0');
                                    minute = String(schedule.startTime[1]).padStart(2, '0');
                                    console.log('🕐 Converted start time array to:', `${hour}:${minute}`);
                                }
                                // Handle LocalTime object format {hour: X, minute: Y}
                                else if (typeof schedule.startTime === 'object' && schedule.startTime.hour !== undefined) {
                                    hour = String(schedule.startTime.hour).padStart(2, '0');
                                    minute = String(schedule.startTime.minute || 0).padStart(2, '0');
                                    console.log('🕐 Converted start time object to:', `${hour}:${minute}`);
                                }
                                // Handle string format "16:36:00"
                                else if (typeof schedule.startTime === 'string') {
                                    const startTimeParts = schedule.startTime.split(':');
                                    if (startTimeParts.length >= 2) {
                                        hour = startTimeParts[0];
                                        minute = startTimeParts[1];
                                        console.log('🕐 Parsed start time string to:', `${hour}:${minute}`);
                                    }
                                }

                                if (hour && minute) {
                                    const period = parseInt(hour) >= 12 ? 'pm' : 'am';
                                    formattedStartTime = `${hour}:${minute} ${period}`;
                                    console.log('✅ Formatted start time:', formattedStartTime);
                                }
                            }

                            if (schedule.endTime) {
                                let hour, minute;

                                // Handle LocalTime array format [hour, minute]
                                if (Array.isArray(schedule.endTime) && schedule.endTime.length >= 2) {
                                    hour = String(schedule.endTime[0]).padStart(2, '0');
                                    minute = String(schedule.endTime[1]).padStart(2, '0');
                                    console.log('🕐 Converted end time array to:', `${hour}:${minute}`);
                                }
                                // Handle LocalTime object format {hour: X, minute: Y}
                                else if (typeof schedule.endTime === 'object' && schedule.endTime.hour !== undefined) {
                                    hour = String(schedule.endTime.hour).padStart(2, '0');
                                    minute = String(schedule.endTime.minute || 0).padStart(2, '0');
                                    console.log('🕐 Converted end time object to:', `${hour}:${minute}`);
                                }
                                // Handle string format "17:36:00"
                                else if (typeof schedule.endTime === 'string') {
                                    const endTimeParts = schedule.endTime.split(':');
                                    if (endTimeParts.length >= 2) {
                                        hour = endTimeParts[0];
                                        minute = endTimeParts[1];
                                        console.log('🕐 Parsed end time string to:', `${hour}:${minute}`);
                                    }
                                }

                                if (hour && minute) {
                                    const period = parseInt(hour) >= 12 ? 'pm' : 'am';
                                    formattedEndTime = `${hour}:${minute} ${period}`;
                                    console.log('✅ Formatted end time:', formattedEndTime);
                                }
                            }
                        } catch (e) {
                            console.error('❌ Error formatting time:', e);
                        }

                        // Format date
                        let formattedDate = 'Date not available';
                        console.log('🗓️ Schedule createdDate:', schedule.createdDate, typeof schedule.createdDate);

                        if (schedule.createdDate) {
                            try {
                                let date;
                                // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                                if (Array.isArray(schedule.createdDate) && schedule.createdDate.length >= 3) {
                                    console.log('📦 Array format detected:', schedule.createdDate);
                                    date = new Date(
                                        schedule.createdDate[0],
                                        schedule.createdDate[1] - 1, // Month is 0-indexed in JS Date
                                        schedule.createdDate[2],
                                        schedule.createdDate[3] || 0,
                                        schedule.createdDate[4] || 0,
                                        schedule.createdDate[5] || 0
                                    );
                                } else if (typeof schedule.createdDate === 'string') {
                                    console.log('📝 String format detected:', schedule.createdDate);
                                    date = new Date(schedule.createdDate);
                                } else if (typeof schedule.createdDate === 'object' && schedule.createdDate.year) {
                                    console.log('📦 Object format detected:', schedule.createdDate);
                                    // Handle LocalDateTime object format
                                    date = new Date(
                                        schedule.createdDate.year,
                                        schedule.createdDate.monthValue - 1,
                                        schedule.createdDate.dayOfMonth,
                                        schedule.createdDate.hour || 0,
                                        schedule.createdDate.minute || 0,
                                        schedule.createdDate.second || 0
                                    );
                                } else {
                                    console.log('🚀 Direct date conversion:', schedule.createdDate);
                                    date = new Date(schedule.createdDate);
                                }

                                console.log('✅ Parsed date:', date, 'Valid:', !isNaN(date.getTime()));

                                if (!isNaN(date.getTime())) {
                                    // Format date as YYYY-MM-DD HH:MMam/pm (same as teacher announcements)
                                    const year = date.getFullYear();
                                    const month = String(date.getMonth() + 1).padStart(2, '0');
                                    const day = String(date.getDate()).padStart(2, '0');

                                    // Format time as HH:MMam/pm
                                    const hours = date.getHours();
                                    const minutes = String(date.getMinutes()).padStart(2, '0');
                                    const period = hours >= 12 ? 'pm' : 'am';

                                    formattedDate = `${year}-${month}-${day} ${hours}:${minutes}${period}`;
                                    console.log('✅ Formatted date:', formattedDate);
                                } else {
                                    console.error('❌ Invalid date created from:', schedule.createdDate);
                                }
                            } catch (e) {
                                console.error('❌ Error formatting date:', e);
                                console.error('❌ Schedule data:', schedule);
                            }
                        } else {
                            console.log('⚠️ No createdDate found in schedule');
                        }

                        card.innerHTML = `
                        <div class="card-header d-flex justify-content-between align-items-center bg-light">
                            <h6 class="mb-0 text-primary">
                                <i class="fas fa-calendar-day me-2"></i>
                                <span class="fw-bold">${schedule.dayOfWeek}</span>
                            </h6>
                            <div>
                                <span class="badge bg-info rounded-pill">${schedule.courseName || 'Course ' + schedule.courseId}</span>
                                <button class="btn btn-sm btn-outline-danger ms-2" onclick="deleteSchedule(${schedule.id})" title="Delete Schedule">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </div>
                        </div>
                        <div class="card-body">
                            <div class="d-flex align-items-center mb-3">
                                <div class="bg-light rounded-circle p-2 me-3">
                                    <i class="fas fa-clock text-success"></i>
                                </div>
                                <div>
                                    <h6 class="mb-0 fw-bold">${formattedStartTime} to ${formattedEndTime}</h6>
                                    <small class="text-muted">Class Time</small>
                                </div>
                            </div>
                            <div class="d-flex align-items-center mb-3">
                                <div class="bg-light rounded-circle p-2 me-3">
                                    <i class="fas fa-map-marker-alt text-danger"></i>
                                </div>
                                <div>
                                    <h6 class="mb-0">${schedule.location || 'Not specified'}</h6>
                                    <small class="text-muted">Location</small>
                                </div>
                            </div>
                            <div class="d-flex align-items-center">
                                <div class="bg-light rounded-circle p-2 me-3">
                                    <i class="fas fa-calendar-check text-info"></i>
                                </div>
                                <div>
                                    <h6 class="mb-0">${formattedDate}</h6>
                                    <small class="text-muted">Created</small>
                                </div>
                            </div>
                        </div>
                    `;
                        container.appendChild(card);
                    });

                } catch (error) {
                    console.error('❌ Error loading schedules:', error);
                    const container = document.getElementById('schedulesList');
                    container.innerHTML = '<p class="text-danger">Error loading schedules.</p>';
                }
            }

            // Delete schedule function
            async function deleteSchedule(scheduleId) {
                if (!confirm('Are you sure you want to delete this class schedule? This action cannot be undone.')) {
                    return;
                }

                try {
                    console.log('🗑️ Deleting schedule:', scheduleId);

                    const response = await fetch(`/api/schedules/${scheduleId}`, {
                        method: 'DELETE'
                    });

                    if (response.ok) {
                        const result = await response.json();
                        console.log('✅ Schedule deleted:', result);

                        if (result.success) {
                            alert('✅ Class schedule deleted successfully!');
                            loadSchedules(); // Reload the list
                        } else {
                            alert('❌ Failed to delete schedule: ' + result.message);
                        }
                    } else {
                        const errorText = await response.text();
                        console.error('❌ Server error:', errorText);
                        alert('❌ Failed to delete schedule: Server error ' + response.status);
                    }

                } catch (error) {
                    console.error('❌ Error deleting schedule:', error);
                    alert('❌ Error deleting schedule: ' + error.message);
                }
            }

            // Load data on page load
            document.addEventListener('DOMContentLoaded', function () {
                loadTeacherCourses();
                loadSchedules();
            });
        </script>
    </body>

    </html>