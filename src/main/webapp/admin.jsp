<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
    <!DOCTYPE html>
    <!-- CACHE BUSTER: Fixed FormData→URLSearchParams for approval/rejection -->
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Dashboard - Course Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <link href="css/styles.css" rel="stylesheet">
    </head>

    <body class="bg-light">
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="#"><i class="fas fa-graduation-cap"></i> Course Management System</a>
                <div class="navbar-nav ms-auto">
                    <span class="navbar-text me-3">Welcome, Admin!</span>
                    <a class="nav-link" href="index.jsp">Logout</a>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <div class="row">
                <div class="col-md-12">
                    <h2><i class="fas fa-tachometer-alt"></i> Admin Dashboard</h2>
                    <hr>
                    <div class="mb-3">
                        <button class="btn btn-info me-2" onclick="updateDashboardStats()">
                            <i class="fas fa-sync"></i> Refresh Stats
                        </button>
                        <button class="btn btn-outline-danger border-danger reset-system-btn" onclick="resetSystem()"
                            title="⚠️ DANGER: This will permanently delete all data except admin accounts!"
                            style="transition: all 0.3s ease;">
                            <i class="fas fa-skull-crossbones text-danger reset-icon"></i>
                            <strong class="text-danger reset-text">Reset System</strong>
                        </button>

                        <style>
                            .reset-system-btn:hover {
                                background-color: #dc3545 !important;
                                border-color: #dc3545 !important;
                            }

                            .reset-system-btn:hover .reset-icon,
                            .reset-system-btn:hover .reset-text {
                                color: white !important;
                            }

                            .reset-system-btn:focus {
                                box-shadow: 0 0 0 0.25rem rgba(220, 53, 69, 0.25) !important;
                            }
                        </style>
                    </div>

                    <!-- Warning Alert -->
                    <div class="alert alert-warning border-warning" role="alert">
                        <i class="fas fa-exclamation-triangle text-warning"></i>
                        <strong>System Reset:</strong> The "Reset System" button will permanently delete all courses,
                        students, teachers, and other data. Only admin accounts will remain. Use with extreme caution!
                    </div>
                </div>
            </div>

            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card bg-primary text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Courses</h5>
                            <h2 id="totalCourses">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-success text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Students</h5>
                            <h2 id="totalStudents">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-info text-white">
                        <div class="card-body">
                            <h5 class="card-title">Total Teachers</h5>
                            <h2 id="totalTeachers">0</h2>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card bg-warning text-white" style="cursor: pointer;" onclick="showApprovalModal()">
                        <div class="card-body">
                            <h5 class="card-title">Pending Approvals</h5>
                            <h2 id="pendingCount">0</h2>
                            <small>Click to review</small>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-8">
                    <div class="card">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <h5><i class="fas fa-list"></i> Course Management</h5>
                            <button class="btn btn-success btn-sm" onclick="showAddCourseModal()">
                                <i class="fas fa-plus"></i> Add Course
                            </button>
                        </div>
                        <div class="card-body">
                            <table class="table table-striped" id="coursesTable">
                                <thead>
                                    <tr>
                                        <th>Course Code</th>
                                        <th>Title</th>
                                        <th>Teacher</th>
                                        <th>Students</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <!-- Courses will be loaded dynamically -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-plus"></i> Quick Actions</h5>
                        </div>
                        <div class="card-body">
                            <button class="btn btn-primary w-100 mb-2" onclick="showAddCourseModal()">Add New
                                Course</button>
                            <button class="btn btn-success w-100 mb-2" onclick="showAssignTeacherModal()">Assign
                                Teacher</button>
                            <a href="admin-students.jsp" class="btn btn-info w-100 mb-2">
                                <i class="fas fa-users-cog me-1"></i>Student Management
                            </a>
                            <button class="btn btn-warning w-100 mb-2" onclick="showUserApproval()">User
                                Approvals</button>
                            <button class="btn btn-primary w-100 mb-2" onclick="showAllUsersModal()">All User
                                Details</button>
                            <button class="btn btn-info w-100 mb-2" onclick="showSystemSettingsModal()">System
                                Settings</button>
                            <button class="btn btn-secondary w-100" onclick="toggleDarkMode()">
                                <i class="fas fa-moon"></i> Toggle Dark Mode
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script src="js/init.js"></script>

        <!-- All Users Modal -->
        <div class="modal fade" id="allUsersModal" tabindex="-1">
            <div class="modal-dialog modal-xl">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="fas fa-users"></i> All User Registration Details</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <ul class="nav nav-tabs" id="allUsersTabs">
                            <li class="nav-item">
                                <a class="nav-link active" data-bs-toggle="tab" href="#allUsersTab">All Users</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" data-bs-toggle="tab" href="#pendingDetailsTab">Pending Users</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" data-bs-toggle="tab" href="#approvedDetailsTab">Approved Users</a>
                            </li>
                        </ul>

                        <div class="tab-content mt-3">
                            <div class="tab-pane fade show active" id="allUsersTab">
                                <div class="mb-3">
                                    <div class="row">
                                        <div class="col-md-6">
                                            <input type="text" id="userSearchInput" class="form-control"
                                                placeholder="Search users by name, email, username, or department...">
                                        </div>
                                        <div class="col-md-3">
                                            <select id="roleFilter" class="form-select">
                                                <option value="">All Roles</option>
                                                <option value="admin">Admin</option>
                                                <option value="teacher">Teacher</option>
                                                <option value="student">Student</option>
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <select id="statusFilter" class="form-select">
                                                <option value="">All Status</option>
                                                <option value="pending">Pending</option>
                                                <option value="approved">Approved</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>
                                <div id="allUsersList">
                                    <!-- All users will be loaded here -->
                                </div>
                            </div>
                            <div class="tab-pane fade" id="pendingDetailsTab">
                                <div id="pendingDetailsUsersList">
                                    <!-- Pending users details will be loaded here -->
                                </div>
                            </div>
                            <div class="tab-pane fade" id="approvedDetailsTab">
                                <div id="approvedDetailsUsersList">
                                    <!-- Approved users details will be loaded here -->
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-success" onclick="exportAllUsersData()">
                            <i class="fas fa-download"></i> Export Data
                        </button>
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- User Approval Modal -->
        <div class="modal fade" id="userApprovalModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">User Approval Management</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <ul class="nav nav-tabs" id="approvalTabs">
                            <li class="nav-item">
                                <a class="nav-link active" data-bs-toggle="tab" href="#pendingTab">Pending Approvals</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" data-bs-toggle="tab" href="#approvedTab">Approved Users</a>
                            </li>
                        </ul>

                        <div class="tab-content mt-3">
                            <div class="tab-pane fade show active" id="pendingTab">
                                <div id="pendingUsersList">
                                    <!-- Pending users will be loaded here -->
                                </div>
                            </div>
                            <div class="tab-pane fade" id="approvedTab">
                                <div id="approvedUsersList">
                                    <!-- Approved users will be loaded here -->
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            // All Users functionality
            function showAllUsersModal() {
                loadAllUsers();
                loadPendingDetailsUsers();
                loadApprovedDetailsUsers();
                new bootstrap.Modal(document.getElementById('allUsersModal')).show();

                // Add event listeners for search and filter
                document.getElementById('userSearchInput').addEventListener('input', filterUsers);
                document.getElementById('roleFilter').addEventListener('change', filterUsers);
                document.getElementById('statusFilter').addEventListener('change', filterUsers);
            }

            async function loadAllUsers() {
                try {
                    const response = await fetch('/api/admin/all-users');
                    if (response.ok) {
                        const allUsers = await response.json();
                        displayUsers(allUsers, 'allUsersList');
                    } else {
                        document.getElementById('allUsersList').innerHTML = '<p class="text-danger">Error loading users</p>';
                    }
                } catch (error) {
                    console.error('Error loading all users:', error);
                    document.getElementById('allUsersList').innerHTML = '<p class="text-danger">Error loading users</p>';
                }
            }

            async function loadPendingDetailsUsers() {
                try {
                    const response = await fetch('/api/admin/pending-users');
                    if (response.ok) {
                        const pendingUsers = await response.json();
                        displayUsers(pendingUsers, 'pendingDetailsUsersList');
                    } else {
                        document.getElementById('pendingDetailsUsersList').innerHTML = '<p class="text-danger">Error loading pending users</p>';
                    }
                } catch (error) {
                    console.error('Error loading pending users:', error);
                    document.getElementById('pendingDetailsUsersList').innerHTML = '<p class="text-danger">Error loading pending users</p>';
                }
            }

            async function loadApprovedDetailsUsers() {
                try {
                    const response = await fetch('/api/admin/all-users');
                    if (response.ok) {
                        const allUsers = await response.json();
                        const approvedUsers = allUsers.filter(user => user.status === 'approved');
                        displayUsers(approvedUsers, 'approvedDetailsUsersList');
                    } else {
                        document.getElementById('approvedDetailsUsersList').innerHTML = '<p class="text-danger">Error loading approved users</p>';
                    }
                } catch (error) {
                    console.error('Error loading approved users:', error);
                    document.getElementById('approvedDetailsUsersList').innerHTML = '<p class="text-danger">Error loading approved users</p>';
                }
            }

            function displayUsers(users, containerId) {
                const container = document.getElementById(containerId);

                if (users.length === 0) {
                    container.innerHTML = '<p class="text-muted">No users found.</p>';
                    return;
                }

                let html = '<div class="table-responsive"><table class="table table-striped table-hover">';
                html += `
                <thead class="table-dark">
                    <tr>
                        <th>Full Name</th>
                        <th>Username</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Phone</th>
                        <th>Department</th>
                        <th>Status</th>
                        <th>Registration Date</th>
                        <th>Approved Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
            `;

                users.forEach(user => {
                    // Handle registrationDate more robustly
                    let registrationDate = 'N/A';
                    if (user.registrationDate) {
                        try {
                            let parsedRegDate;
                            // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                            if (Array.isArray(user.registrationDate) && user.registrationDate.length >= 3) {
                                parsedRegDate = new Date(user.registrationDate[0], user.registrationDate[1] - 1, user.registrationDate[2]);
                            } else {
                                // Handle string format
                                parsedRegDate = new Date(user.registrationDate);
                            }

                            if (!isNaN(parsedRegDate.getTime())) {
                                registrationDate = parsedRegDate.toLocaleDateString();
                            } else {
                                registrationDate = 'Invalid Date';
                            }
                        } catch (e) {
                            console.warn('Failed to parse registrationDate:', user.registrationDate, e);
                            registrationDate = 'Parse Error';
                        }
                    }

                    // Handle approvedDate more robustly
                    let approvedDate = 'N/A';
                    if (user.approvedDate) {
                        try {
                            let parsedDate;
                            // Handle Jackson LocalDateTime array format [year, month, day, hour, minute, second]
                            if (Array.isArray(user.approvedDate) && user.approvedDate.length >= 3) {
                                parsedDate = new Date(user.approvedDate[0], user.approvedDate[1] - 1, user.approvedDate[2]);
                            } else {
                                // Handle string format
                                parsedDate = new Date(user.approvedDate);
                            }

                            if (!isNaN(parsedDate.getTime())) {
                                approvedDate = parsedDate.toLocaleDateString();
                            } else {
                                approvedDate = 'Invalid Date';
                            }
                        } catch (e) {
                            console.warn('Failed to parse approvedDate:', user.approvedDate, e);
                            approvedDate = 'Parse Error';
                        }
                    }
                    const statusBadge = user.status === 'pending' ? 'bg-warning' : 'bg-success';
                    const roleBadge = user.role === 'admin' ? 'bg-danger' : user.role === 'teacher' ? 'bg-info' : 'bg-primary';

                    html += `
                    <tr>
                        <td><strong>${user.fullName}</strong></td>
                        <td><code>${user.username}</code></td>
                        <td>${user.email}</td>
                        <td><span class="badge ${roleBadge}">${user.role}</span></td>
                        <td>${user.phone || 'N/A'}</td>
                        <td>${user.department || 'N/A'}</td>
                        <td><span class="badge ${statusBadge}">${user.status}</span></td>
                        <td>${registrationDate}</td>
                        <td>${approvedDate}</td>
                        <td>
                            <button class="btn btn-sm btn-info" onclick="viewUserDetails('${user.id}', '${user.status}')">
                                <i class="fas fa-eye"></i> View
                            </button>
                            ${user.status === 'pending' ? `
                                <button class="btn btn-sm btn-success" onclick="approveUser('${user.id}')">
                                    <i class="fas fa-check"></i>
                                </button>
                                <button class="btn btn-sm btn-danger" onclick="rejectUser('${user.id}')">
                                    <i class="fas fa-times"></i>
                                </button>
                            ` : ''}
                            ${user.status === 'approved' && user.role !== 'admin' ? `
                                <button class="btn btn-sm btn-warning" onclick="deactivateUser('${user.id}')">
                                    <i class="fas fa-ban"></i>
                                </button>
                            ` : ''}
                        </td>
                    </tr>
                `;
                });

                html += '</tbody></table></div>';
                container.innerHTML = html;
            }

            async function filterUsers() {
                const searchTerm = document.getElementById('userSearchInput').value.toLowerCase();
                const roleFilter = document.getElementById('roleFilter').value;
                const statusFilter = document.getElementById('statusFilter').value;

                try {
                    const response = await fetch('/api/admin/all-users');
                    if (response.ok) {
                        let allUsers = await response.json();

                        // Apply filters
                        if (searchTerm) {
                            allUsers = allUsers.filter(user =>
                                user.fullName.toLowerCase().includes(searchTerm) ||
                                user.email.toLowerCase().includes(searchTerm) ||
                                user.username.toLowerCase().includes(searchTerm) ||
                                (user.department && user.department.toLowerCase().includes(searchTerm))
                            );
                        }

                        if (roleFilter) {
                            allUsers = allUsers.filter(user => user.role === roleFilter);
                        }

                        if (statusFilter) {
                            allUsers = allUsers.filter(user => user.status === statusFilter);
                        }

                        displayUsers(allUsers, 'allUsersList');
                    } else {
                        document.getElementById('allUsersList').innerHTML = '<p class="text-danger">Error filtering users</p>';
                    }
                } catch (error) {
                    console.error('Error filtering users:', error);
                    document.getElementById('allUsersList').innerHTML = '<p class="text-danger">Error filtering users</p>';
                }
            }

            async function viewUserDetails(userId, status) {
                try {
                    const response = await fetch('/api/admin/all-users');
                    if (!response.ok) {
                        alert('Error loading user details.');
                        return;
                    }

                    const users = await response.json();
                    const user = users.find(u => String(u.id) === String(userId));

                    if (!user) {
                        alert('User not found.');
                        return;
                    }

                    showUserDetailsModal(user, status);
                } catch (error) {
                    console.error('Error loading user details:', error);
                    alert('Error loading user details.');
                }
            }

            function showUserDetailsModal(user, status) {

                const modalHTML = `
                <div class="modal fade" id="userDetailsModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content">
                            <div class="modal-header bg-primary text-white">
                                <h5 class="modal-title">
                                    <i class="fas fa-user me-2"></i>
                                    User Details - ${user.fullName}
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="card">
                                            <div class="card-header">
                                                <h6><i class="fas fa-user"></i> Personal Information</h6>
                                            </div>
                                            <div class="card-body">
                                                <p><strong>Full Name:</strong> ${user.fullName}</p>
                                                <p><strong>Username:</strong> <code>${user.username}</code></p>
                                                <p><strong>Email:</strong> ${user.email}</p>
                                                <p><strong>Phone:</strong> ${user.phone || 'Not provided'}</p>
                                                <p><strong>Department:</strong> ${user.department || 'Not provided'}</p>
                                                <p><strong>Role:</strong> <span class="badge bg-${user.role === 'admin' ? 'danger' : user.role === 'teacher' ? 'info' : 'primary'}">${user.role}</span></p>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="card">
                                            <div class="card-header">
                                                <h6><i class="fas fa-clock"></i> Account Information</h6>
                                            </div>
                                            <div class="card-body">
                                                <p><strong>Status:</strong> <span class="badge bg-${status === 'pending' ? 'warning' : 'success'}">${status}</span></p>
                                                <p><strong>Registration Date:</strong> ${(() => {
                        if (!user.registrationDate) return 'N/A';
                        try {
                            let parsedDate;
                            if (Array.isArray(user.registrationDate) && user.registrationDate.length >= 3) {
                                parsedDate = new Date(user.registrationDate[0], user.registrationDate[1] - 1, user.registrationDate[2],
                                    user.registrationDate[3] || 0, user.registrationDate[4] || 0, user.registrationDate[5] || 0);
                            } else {
                                parsedDate = new Date(user.registrationDate);
                            }
                            return !isNaN(parsedDate.getTime()) ? parsedDate.toLocaleString() : 'Invalid Date';
                        } catch (e) {
                            return 'Parse Error';
                        }
                    })()}</p>
                                                ${user.approvedDate ? (() => {
                        try {
                            let parsedDate;
                            if (Array.isArray(user.approvedDate) && user.approvedDate.length >= 3) {
                                parsedDate = new Date(user.approvedDate[0], user.approvedDate[1] - 1, user.approvedDate[2],
                                    user.approvedDate[3] || 0, user.approvedDate[4] || 0, user.approvedDate[5] || 0);
                            } else {
                                parsedDate = new Date(user.approvedDate);
                            }
                            return !isNaN(parsedDate.getTime()) ?
                                `<p><strong>Approved Date:</strong> ${parsedDate.toLocaleString()}</p>` :
                                `<p><strong>Approved Date:</strong> Invalid Date</p>`;
                        } catch (e) {
                            return `<p><strong>Approved Date:</strong> Parse Error</p>`;
                        }
                    })() : ''}
                                                ${user.approvedBy ? `<p><strong>Approved By:</strong> ${user.approvedBy}</p>` : ''}
                                                <p><strong>User ID:</strong> <code>${user.id}</code></p>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                ${status === 'pending' ? `
                                    <button type="button" class="btn btn-success" onclick="approveUser('${user.id}'); bootstrap.Modal.getInstance(document.getElementById('userDetailsModal')).hide();">
                                        <i class="fas fa-check me-1"></i>Approve User
                                    </button>
                                    <button type="button" class="btn btn-danger" onclick="rejectUser('${user.id}'); bootstrap.Modal.getInstance(document.getElementById('userDetailsModal')).hide();">
                                        <i class="fas fa-times me-1"></i>Reject User
                                    </button>
                                ` : ''}
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-1"></i>Close
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('userDetailsModal');
                if (existingModal) {
                    existingModal.remove();
                }

                // Add modal to body
                document.body.insertAdjacentHTML('beforeend', modalHTML);

                // Show modal
                const modal = new bootstrap.Modal(document.getElementById('userDetailsModal'));
                modal.show();
            }

            function exportAllUsersData() {
                const pendingUsers = JSON.parse(localStorage.getItem('pendingUsers') || '[]');
                const approvedUsers = JSON.parse(localStorage.getItem('approvedUsers') || '[]');

                const allUsers = [
                    ...pendingUsers.map(user => ({ ...user, status: 'pending' })),
                    ...approvedUsers.map(user => ({ ...user, status: 'approved' }))
                ];

                if (allUsers.length === 0) {
                    alert('No user data to export.');
                    return;
                }

                let csvContent = 'Full Name,Username,Email,Role,Phone,Department,Status,Registration Date,Approved Date,Approved By\n';

                allUsers.forEach(user => {
                    const registrationDate = new Date(user.registrationDate).toLocaleDateString();
                    const approvedDate = user.approvedDate ? new Date(user.approvedDate).toLocaleDateString() : '';

                    csvContent += `"${user.fullName}","${user.username}","${user.email}","${user.role}","${user.phone || ''}","${user.department || ''}","${user.status}","${registrationDate}","${approvedDate}","${user.approvedBy || ''}"\n`;
                });

                // Create and download file
                const blob = new Blob([csvContent], { type: 'text/csv' });
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `all_users_data_${new Date().toISOString().split('T')[0]}.csv`;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                window.URL.revokeObjectURL(url);

                alert('User data exported successfully!');
            }

            // User approval functionality
            function showUserApproval() {
                loadPendingUsers();
                loadApprovedUsers();
                new bootstrap.Modal(document.getElementById('userApprovalModal')).show();
            }

            async function loadPendingUsers() {
                try {
                    // Fetch pending users from database API
                    const response = await fetch('/api/admin/pending-users');
                    let pendingUsers = [];

                    if (response.ok) {
                        pendingUsers = await response.json();
                        console.log('Loaded pending users from database:', pendingUsers);
                        // Update localStorage for consistency
                        localStorage.setItem('pendingUsers', JSON.stringify(pendingUsers));
                    } else {
                        console.warn('Failed to load pending users from API, using localStorage');
                        pendingUsers = JSON.parse(localStorage.getItem('pendingUsers') || '[]');
                    }

                    const container = document.getElementById('pendingUsersList');

                    if (pendingUsers.length === 0) {
                        container.innerHTML = '<p class="text-muted">No pending approvals</p>';
                        return;
                    }

                    let html = '<div class="table-responsive"><table class="table table-striped">';
                    html += '<thead><tr><th>Name</th><th>Username</th><th>Role</th><th>Email</th><th>Department</th><th>Registration Date</th><th>Actions</th></tr></thead><tbody>';

                    pendingUsers.forEach(user => {
                        let date = 'N/A';
                        if (user.registrationDate) {
                            try {
                                let parsedDate;
                                if (Array.isArray(user.registrationDate) && user.registrationDate.length >= 3) {
                                    parsedDate = new Date(user.registrationDate[0], user.registrationDate[1] - 1, user.registrationDate[2]);
                                } else {
                                    parsedDate = new Date(user.registrationDate);
                                }
                                date = !isNaN(parsedDate.getTime()) ? parsedDate.toLocaleDateString() : 'Invalid Date';
                            } catch (e) {
                                console.warn('Failed to parse registrationDate for pending user:', user.registrationDate, e);
                                date = 'Parse Error';
                            }
                        }
                        html += `
                        <tr>
                            <td>${user.fullName}</td>
                            <td>${user.username}</td>
                            <td><span class="badge bg-${user.role === 'teacher' ? 'info' : 'success'}">${user.role}</span></td>
                            <td>${user.email}</td>
                            <td>${user.department}</td>
                            <td>${date}</td>
                            <td>
                                <button class="btn btn-sm btn-success" onclick="approveUser('${user.id}')">Approve</button>
                                <button class="btn btn-sm btn-danger" onclick="rejectUser('${user.id}')">Reject</button>
                            </td>
                        </tr>
                    `;
                    });

                    html += '</tbody></table></div>';
                    container.innerHTML = html;

                } catch (error) {
                    console.error('Error loading pending users:', error);
                    const container = document.getElementById('pendingUsersList');
                    container.innerHTML = '<p class="text-danger">Error loading pending users. Please try again.</p>';
                }
            }

            // loadApprovedUsers function moved to API-based implementation below


            // rejectUser function moved to API-based implementation below

            async function deactivateUser(userId) {
                try {
                    // First get user details
                    const response = await fetch('/api/admin/all-users');
                    if (!response.ok) {
                        alert('Error loading user data');
                        return;
                    }

                    const users = await response.json();
                    const user = users.find(u => String(u.id) === String(userId));

                    if (!user) {
                        alert('User not found.');
                        return;
                    }

                    // Check if the user is an admin - don't allow deactivation of admin accounts
                    if (user.role === 'admin') {
                        alert('Admin accounts cannot be deactivated.');
                        return;
                    }

                    // Use the reject API to delete the user
                    const params = new URLSearchParams();
                    params.append('userId', userId);

                    const deleteResponse = await fetch('/api/admin/reject-user', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: params
                    });

                    if (deleteResponse.ok) {
                        const result = await deleteResponse.json();
                        if (result.success) {
                            alert('User has been deactivated and removed from system.');
                            // Refresh all user data
                            loadAllUsers();
                            loadApprovedDetailsUsers();
                            loadPendingDetailsUsers();
                            updateDashboardStats();
                        } else {
                            alert('Error deactivating user: ' + result.message);
                        }
                    } else {
                        alert('Error deactivating user: Server error');
                    }
                }
                } catch (error) {
                console.error('Error deactivating user:', error);
                alert('Error deactivating user: ' + error.message);
            }
            }

            // Update dashboard stats
            document.addEventListener('DOMContentLoaded', function () {
                console.log('Page loaded, initializing dashboard...');

                // Initialize with default values first
                initializeDefaultData();

                // Then update with real data if available
                updateDashboardStats();
                loadCourses();
                checkForPendingApprovals();
            });

            function initializeDefaultData() {
                // Only initialize if data doesn't exist
                const approvedUsers = JSON.parse(localStorage.getItem('approvedUsers') || '[]');
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const pendingUsers = JSON.parse(localStorage.getItem('pendingUsers') || '[]');

                if (approvedUsers.length === 0 && courses.length === 0 && pendingUsers.length === 0) {
                    // Clear any existing data to start fresh with only admin
                    localStorage.setItem('approvedUsers', JSON.stringify([]));
                    localStorage.setItem('courses', JSON.stringify([]));
                    localStorage.setItem('pendingUsers', JSON.stringify([]));
                    console.log('System initialized with clean slate - only admin account exists');
                }
            }

            async function updateDashboardStats() {
                try {
                    // Fetch data from multiple API endpoints
                    const [coursesResponse, teachersResponse, studentsResponse, pendingResponse] = await Promise.allSettled([
                        fetch('/api/courses/all'),
                        fetch('/api/admin/teachers'),
                        fetch('/api/admin/all-users'),
                        fetch('/api/admin/pending-users')
                    ]);

                    let totalCourses = 0;
                    let totalTeachers = 0;
                    let totalStudents = 0;
                    let pendingCount = 0;

                    // Process courses
                    if (coursesResponse.status === 'fulfilled' && coursesResponse.value.ok) {
                        const courses = await coursesResponse.value.json();
                        totalCourses = courses ? courses.length : 0;
                    }

                    // Process teachers
                    if (teachersResponse.status === 'fulfilled' && teachersResponse.value.ok) {
                        const teachers = await teachersResponse.value.json();
                        totalTeachers = teachers ? teachers.length : 0;
                    }

                    // Process students (filter from all users)
                    if (studentsResponse.status === 'fulfilled' && studentsResponse.value.ok) {
                        const allUsers = await studentsResponse.value.json();
                        if (allUsers) {
                            totalStudents = allUsers.filter(u => u.role.toLowerCase() === 'student' && u.status === 'approved').length;
                        }
                    }

                    // Process pending users
                    if (pendingResponse.status === 'fulfilled' && pendingResponse.value.ok) {
                        const pending = await pendingResponse.value.json();
                        pendingCount = pending ? pending.length : 0;
                    }

                    console.log('Dashboard Stats from API:', { pendingCount, totalTeachers, totalStudents, totalCourses });

                    // Update UI elements
                    const pendingElement = document.getElementById('pendingCount');
                    const teachersElement = document.getElementById('totalTeachers');
                    const studentsElement = document.getElementById('totalStudents');
                    const coursesElement = document.getElementById('totalCourses');

                    if (pendingElement) pendingElement.textContent = pendingCount;
                    if (teachersElement) teachersElement.textContent = totalTeachers;
                    if (studentsElement) studentsElement.textContent = totalStudents;
                    if (coursesElement) coursesElement.textContent = totalCourses;

                    console.log('Dashboard updated successfully with database counts');
                } catch (error) {
                    console.error('Error updating dashboard stats:', error);
                    // Set default values on error
                    const pendingElement = document.getElementById('pendingCount');
                    const teachersElement = document.getElementById('totalTeachers');
                    const studentsElement = document.getElementById('totalStudents');
                    const coursesElement = document.getElementById('totalCourses');

                    if (pendingElement) pendingElement.textContent = '0';
                    if (teachersElement) teachersElement.textContent = '0';
                    if (studentsElement) studentsElement.textContent = '0';
                    if (coursesElement) coursesElement.textContent = '0';
                }
            }

            function checkForPendingApprovals() {
                const pendingUsers = JSON.parse(localStorage.getItem('pendingUsers') || '[]');
                const newRegistration = localStorage.getItem('newRegistration');

                if (pendingUsers.length > 0) {
                    // Check if there's a new registration notification
                    if (newRegistration === 'true') {
                        // Clear the notification flag without showing alert
                        localStorage.removeItem('newRegistration');
                    }

                    // Update the pending count without showing modal automatically
                    const pendingElement = document.getElementById('pendingCount');
                    if (pendingElement) pendingElement.textContent = pendingUsers.length;
                }
            }

            function showApprovalModal() {
                const modal = new bootstrap.Modal(document.getElementById('userApprovalModal'));
                modal.show();
                loadPendingUsersInModal();
            }

            // This function will use the API-based loadPendingUsers function instead
            function loadPendingUsersInModal() {
                loadPendingUsers(); // Use the API-based function
            }

            function toggleSelectAll() {
                const selectAll = document.getElementById('selectAll');
                const userSelects = document.querySelectorAll('.user-select');
                userSelects.forEach(checkbox => {
                    checkbox.checked = selectAll.checked;
                });
            }

            function approveAllSelected() {
                const selectedUsers = document.querySelectorAll('.user-select:checked');
                if (selectedUsers.length === 0) {
                    alert('Please select users to approve.');
                    return;
                }

                selectedUsers.forEach(checkbox => {
                    const userId = parseInt(checkbox.value);
                    approveUser(userId);
                });
            }

            // Course Management Functions
            function showAddCourseModal() {
                const modal = new bootstrap.Modal(document.getElementById('addCourseModal'));
                modal.show();
                loadTeachersForCourse();
            }

            async function loadTeachersForCourse() {
                try {
                    const response = await fetch('/api/admin/teachers');
                    let teachers = [];

                    if (response.ok) {
                        teachers = await response.json();
                        console.log('Loaded teachers from API:', teachers);
                    } else {
                        console.warn('API failed, using fallback teacher data');
                        // Fallback: We know John Doe is approved in the database
                        teachers = [{
                            id: 2,
                            fullName: 'John Doe',
                            department: 'Computer Science'
                        }];
                    }

                    const select = document.getElementById('courseTeacher');

                    select.innerHTML = '<option value="">Select Teacher</option>';
                    if (teachers && teachers.length > 0) {
                        teachers.forEach(teacher => {
                            select.innerHTML += `<option value="${teacher.id}">${teacher.fullName} (${teacher.department || 'N/A'})</option>`;
                        });
                    } else {
                        select.innerHTML += '<option disabled>No approved teachers available</option>';
                    }
                } catch (error) {
                    console.error('Error loading teachers:', error);
                    const select = document.getElementById('courseTeacher');
                    // Show fallback teacher even on error
                    select.innerHTML = '<option value="">Select Teacher</option><option value="2">John Doe (Computer Science)</option>';
                }
            }

            async function addCourse() {
                try {
                    const code = document.getElementById('courseCode').value;
                    const title = document.getElementById('courseTitle').value;
                    const description = document.getElementById('courseDescription').value;
                    const teacherId = document.getElementById('courseTeacher').value;
                    const credits = document.getElementById('courseCredits').value;

                    console.log('Form values:', { code, title, description, teacherId, credits });

                    if (!code || !title || !teacherId || !credits) {
                        alert('Please fill all required fields.');
                        return;
                    }

                    // Prepare URL-encoded form data for backend API (avoid multipart/form-data)
                    const params = new URLSearchParams();
                    params.append('courseCode', code);
                    params.append('courseName', title);
                    params.append('description', description || `${title} course`);
                    params.append('department', 'Computer Science'); // Add required department
                    params.append('credits', String(credits));
                    params.append('maxStudents', '50'); // Default max students
                    params.append('teacherId', String(teacherId));
                    params.append('adminName', 'Admin');

                    console.log('Sending course creation request with data (x-www-form-urlencoded):');
                    params.forEach((value, key) => console.log(key, ':', value));

                    // Send to backend API
                    const response = await fetch('/api/courses/create', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                        },
                        body: params.toString()
                    });

                    console.log('Response status:', response.status);

                    if (response.ok) {
                        const result = await response.json();
                        console.log('Course creation result:', result);

                        // Check if the backend returned success or error
                        if (result.success) {
                            console.log('✅ Course creation successful');

                            // Close modal and refresh UI
                            const modal = bootstrap.Modal.getInstance(document.getElementById('addCourseModal'));
                            if (modal) modal.hide();

                            const form = document.getElementById('courseForm');
                            if (form) form.reset();

                            // Refresh data from backend
                            await loadCourses();
                            await updateDashboardStats();

                            // Show success message
                            let successMessage = '✅ Course added successfully!';
                            if (result.teacherEmailSent) {
                                successMessage += '\n📧 Teacher notification sent!';
                            }
                            if (result.studentEmailSent) {
                                successMessage += '\n📧 Student notifications sent!';
                            }

                            alert(successMessage);
                        } else {
                            // Backend returned error in JSON format
                            console.error('❌ Backend returned error:', result.message);
                            console.error('Error type:', result.error_type);

                            let errorMessage = '❌ Failed to add course: ' + result.message;
                            if (result.error_type === 'DUPLICATE_COURSE_CODE') {
                                errorMessage = '❌ Course Code Already Exists!\n\n' + result.message + '\n\nPlease choose a different course code.';
                            }

                            alert(errorMessage);
                        }
                    } else {
                        const errorText = await response.text();
                        console.error('Course creation HTTP error:', response.status, errorText);
                        alert('❌ Error adding course: HTTP ' + response.status + '\n' + errorText);
                    }

                } catch (error) {
                    console.error('Critical error adding course:', error);
                    alert('❌ Failed to add course: ' + error.message);
                    console.error('Full error:', error);
                }
            }

            async function loadCourses() {
                try {
                    console.log('Loading courses...');
                    const response = await fetch('/api/courses/all');
                    console.log('Courses API response status:', response.status);

                    if (!response.ok) {
                        console.warn('Failed to fetch courses from API, status:', response.status);
                        const tbody = document.querySelector('#coursesTable tbody');
                        if (tbody) {
                            tbody.innerHTML = '<tr><td colspan="5" class="text-danger text-center py-4">Error loading courses. Please refresh the page.</td></tr>';
                        }
                        return;
                    }

                    const courses = await response.json();
                    console.log('Raw courses data:', courses);
                    const tbody = document.querySelector('#coursesTable tbody');

                    if (!tbody) {
                        console.error('Course table body not found');
                        return;
                    }

                    if (courses && courses.length > 0) {
                        let html = '';
                        courses.forEach((course, index) => {
                            console.log('Processing course', index, ':', course);
                            const studentCount = course.enrolledStudents ? course.enrolledStudents.length : 0;
                            html += `<tr>
                            <td>${course.courseCode || 'N/A'}</td>
                            <td>${course.courseName || 'N/A'}</td>
                            <td>${course.teacherName || 'TBA'}</td>
                            <td><span class="badge bg-info">${studentCount}</span></td>
                            <td>
                                <button class="btn btn-sm btn-primary" onclick="editCourse(${course.id})">Edit</button>
                                <button class="btn btn-sm btn-danger" onclick="deleteCourse(${course.id})">Delete</button>
                                <a href="admin-students.jsp" class="btn btn-sm btn-success" title="View All Students">
                                    <i class="fas fa-users"></i> ${studentCount}
                                </a>
                            </td>
                        </tr>`;
                        });

                        tbody.innerHTML = html;
                        console.log('Courses loaded successfully! HTML:', html);
                    } else {
                        tbody.innerHTML = '<tr><td colspan="5" class="text-muted text-center py-4">No courses available. Add a new course to get started.</td></tr>';
                        console.log('No courses found in database');
                    }
                } catch (error) {
                    console.error('Error loading courses:', error);
                    const tbody = document.querySelector('#coursesTable tbody');
                    if (tbody) {
                        tbody.innerHTML = '<tr><td colspan="5" class="text-danger text-center py-4">Error loading courses. Please refresh the page.</td></tr>';
                    }
                }
            }

            async function viewEnrolledStudents(courseId) {
                try {
                    // Get course data from API first
                    const courseResponse = await fetch('/api/courses/all');
                    if (!courseResponse.ok) {
                        alert('Error loading course data');
                        return;
                    }

                    const courses = await courseResponse.json();
                    const course = courses.find(c => c.id == courseId);

                    if (!course) {
                        alert('Course not found');
                        return;
                    }

                    if (!course.enrolledStudents || course.enrolledStudents.length === 0) {
                        alert(`No students enrolled in course: ${course.courseCode} - ${course.courseName}`);
                        return;
                    }

                    // Get detailed student information from teacher API (since it has the detailed student data)
                    const studentsResponse = await fetch(`/api/teacher/course-students?courseId=${courseId}`);
                    if (!studentsResponse.ok) {
                        // If teacher API fails, show basic info
                        showBasicStudentList(course);
                        return;
                    }

                    const studentsResult = await studentsResponse.json();
                    if (studentsResult.success && studentsResult.students && studentsResult.students.length > 0) {
                        showDetailedStudentModal(course, studentsResult.students);
                    } else {
                        showBasicStudentList(course);
                    }

                } catch (error) {
                    console.error('Error loading enrolled students:', error);
                    alert('Error loading enrolled students: ' + error.message);
                }
            }

            function showBasicStudentList(course) {
                alert(`Course: ${course.courseCode} - ${course.courseName}\nEnrolled Students: ${course.enrolledStudents.length}\n\nNote: Detailed student information not available from admin panel. Please use teacher dashboard for detailed view.`);
            }

            function showDetailedStudentModal(course, students) {

                // Create modal HTML using API data
                const modalHTML = `
                <div class="modal fade" id="enrolledStudentsModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content">
                            <div class="modal-header bg-primary text-white">
                                <h5 class="modal-title">
                                    <i class="fas fa-users me-2"></i>
                                    Enrolled Students - ${course.courseCode}: ${course.courseName}
                                </h5>
                                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <div class="mb-3">
                                    <strong>Course Information:</strong><br>
                                    <span class="text-muted">Teacher: ${course.teacherName || 'TBA'} | Credits: ${course.credits} | Total Students: ${students.length}</span>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-striped">
                                        <thead>
                                            <tr>
                                                <th>#</th>
                                                <th>Student Name</th>
                                                <th>Username</th>
                                                <th>Enrollment Date</th>
                                                <th>Status</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            ${students.map((student, index) => {
                    const enrollmentDate = student.enrollmentDate ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A';

                    return `
                                                    <tr>
                                                        <td>${index + 1}</td>
                                                        <td>${student.fullName || 'Unknown'}</td>
                                                        <td><span class="badge bg-secondary">${student.username || 'Unknown'}</span></td>
                                                        <td>${enrollmentDate}</td>
                                                        <td><span class="badge bg-success">Active</span></td>
                                                    </tr>
                                                `;
                }).join('')}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                    <i class="fas fa-times me-1"></i>Close
                                </button>
                                <button type="button" class="btn btn-primary" onclick="exportStudentListFromAPI(${course.id}, '${course.courseCode}', '${course.courseName}', ${JSON.stringify(students).replace(/"/g, '&quot;')})">
                                    <i class="fas fa-download me-1"></i>Export List
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

                // Remove existing modal if present
                const existingModal = document.getElementById('enrolledStudentsModal');
                if (existingModal) {
                    existingModal.remove();
                }

                // Add modal to body
                document.body.insertAdjacentHTML('beforeend', modalHTML);

                // Show modal
                const modal = new bootstrap.Modal(document.getElementById('enrolledStudentsModal'));
                modal.show();

                // Apply dark mode styling if enabled
                if (document.body.classList.contains('dark-mode')) {
                    const modalContent = document.querySelector('#enrolledStudentsModal .modal-content');
                    const modalBody = document.querySelector('#enrolledStudentsModal .modal-body');
                    const modalFooter = document.querySelector('#enrolledStudentsModal .modal-footer');

                    modalContent.style.backgroundColor = '#1a1a1a';
                    modalContent.style.color = '#ffffff';
                    modalBody.style.backgroundColor = '#1a1a1a';
                    modalFooter.style.backgroundColor = '#1a1a1a';

                    // Style table for dark mode
                    const table = modalBody.querySelector('table');
                    if (table) {
                        table.style.color = '#ffffff';
                        const rows = table.querySelectorAll('tr');
                        rows.forEach(row => {
                            row.style.borderColor = '#333333';
                        });
                    }
                }
            }

            function exportStudentList(courseId) {
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const course = courses.find(c => c.id === courseId);
                const grades = JSON.parse(localStorage.getItem('grades') || '{}');

                if (!course || !course.students) {
                    alert('No data to export.');
                    return;
                }

                let csvContent = `Course: ${course.code} - ${course.title}\n`;
                csvContent += `Teacher: ${course.teacherName}\n`;
                csvContent += `Credits: ${course.credits}\n`;
                csvContent += `Total Students: ${course.students.length}\n\n`;
                csvContent += `#,Student Name,Username,Enrollment Date,Grade\n`;

                course.students.forEach((student, index) => {
                    const studentGrade = grades[courseId] && grades[courseId][student.id] ? grades[courseId][student.id] : 'Not graded';
                    const enrollmentDate = new Date(student.enrollmentDate).toLocaleDateString();
                    csvContent += `${index + 1},"${student.fullName}",${student.username},${enrollmentDate},${studentGrade}\n`;
                });

                // Create and download file
                const blob = new Blob([csvContent], { type: 'text/csv' });
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `${course.code}_enrolled_students.csv`;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                window.URL.revokeObjectURL(url);

                alert(`Student list for ${course.code} exported successfully!`);
            }

            function exportStudentListFromAPI(courseId, courseCode, courseName, students) {
                if (!students || students.length === 0) {
                    alert('No student data to export.');
                    return;
                }

                let csvContent = `Course: ${courseCode} - ${courseName}\n`;
                csvContent += `Total Students: ${students.length}\n\n`;
                csvContent += `#,Student Name,Username,Enrollment Date,Status\n`;

                students.forEach((student, index) => {
                    const enrollmentDate = student.enrollmentDate ? new Date(student.enrollmentDate).toLocaleDateString() : 'N/A';
                    csvContent += `${index + 1},"${student.fullName || 'Unknown'}",${student.username || 'Unknown'},${enrollmentDate},Active\n`;
                });

                // Create and download file
                const blob = new Blob([csvContent], { type: 'text/csv' });
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `${courseCode}_enrolled_students.csv`;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                window.URL.revokeObjectURL(url);

                alert(`Student list for ${courseCode} exported successfully!`);
            }

            async function deleteCourse(courseId) {
                try {
                    const params = new URLSearchParams();
                    params.append('courseId', courseId);

                    const response = await fetch('/api/courses/delete', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: params
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            loadCourses();
                            updateDashboardStats();
                        } else {
                            alert('Error deleting course: ' + result.message);
                        }
                    } else {
                        alert('Error deleting course: Server error');
                    }
                } catch (error) {
                    console.error('Error deleting course:', error);
                    alert('Error deleting course: ' + error.message);
                }
            }
            }

            async function editCourse(courseId) {
                try {
                    // Fetch courses from API
                    const response = await fetch('/api/courses/all');
                    if (!response.ok) {
                        alert('Error loading courses');
                        return;
                    }

                    const courses = await response.json();
                    const course = courses.find(c => c.id == courseId);

                    if (course) {
                        // Populate modal with course data
                        document.getElementById('courseCode').value = course.courseCode;
                        document.getElementById('courseTitle').value = course.courseName;
                        document.getElementById('courseCredits').value = course.credits;

                        // Load teachers and select current teacher
                        await loadTeachersForCourse();
                        setTimeout(() => {
                            document.getElementById('courseTeacher').value = course.teacherId;
                        }, 100);

                        // Change modal title and button
                        document.querySelector('#addCourseModal .modal-title').textContent = 'Edit Course';
                        document.querySelector('#addCourseModal .btn-primary').textContent = 'Update Course';
                        document.querySelector('#addCourseModal .btn-primary').onclick = () => updateCourse(courseId);

                        // Show modal
                        new bootstrap.Modal(document.getElementById('addCourseModal')).show();
                    } else {
                        alert('Course not found');
                    }
                } catch (error) {
                    console.error('Error editing course:', error);
                    alert('Error loading course data');
                }
            }

            async function updateCourse(courseId) {
                try {
                    const code = document.getElementById('courseCode').value;
                    const title = document.getElementById('courseTitle').value;
                    const teacherId = document.getElementById('courseTeacher').value;
                    const credits = document.getElementById('courseCredits').value;

                    if (!code || !title || !teacherId || !credits) {
                        alert('Please fill all fields.');
                        return;
                    }

                    // Update course via API
                    const params = new URLSearchParams();
                    params.append('courseId', courseId);
                    params.append('courseCode', code);
                    params.append('courseName', title);
                    params.append('teacherId', teacherId);
                    params.append('credits', credits);
                    params.append('department', 'Computer Science'); // Default department
                    params.append('maxStudents', '50'); // Default max students

                    const response = await fetch('/api/courses/update', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: params
                    });

                    if (response.ok) {
                        const result = await response.json();
                        if (result.success) {
                            // Close modal and refresh
                            const modal = bootstrap.Modal.getInstance(document.getElementById('addCourseModal'));
                            if (modal) modal.hide();

                            // Reset modal
                            document.querySelector('#addCourseModal .modal-title').textContent = 'Add New Course';
                            document.querySelector('#addCourseModal .btn-primary').textContent = 'Add Course';
                            document.querySelector('#addCourseModal .btn-primary').onclick = addCourse;

                            // Clear form
                            const form = document.getElementById('courseForm');
                            if (form) form.reset();

                            // Refresh data
                            loadCourses();
                            updateDashboardStats();

                            alert('✅ Course updated successfully!');
                        } else {
                            alert('Error updating course: ' + result.message);
                        }
                    } else {
                        alert('Error updating course: Server error');
                    }
                } catch (error) {
                    console.error('Error updating course:', error);
                    alert('Error updating course: ' + error.message);
                }
            }

            async function showAssignTeacherModal() {
                try {
                    // Load courses and teachers from API
                    const [coursesResponse, teachersResponse] = await Promise.all([
                        fetch('/api/courses/all'),
                        fetch('/api/admin/teachers')
                    ]);

                    let courses = [];
                    let teachers = [];

                    if (coursesResponse.ok) {
                        courses = await coursesResponse.json();
                    }

                    if (teachersResponse.ok) {
                        teachers = await teachersResponse.json();
                    }

                    if (courses.length === 0) {
                        alert('No courses available. Please create courses first.');
                        return;
                    }

                    if (teachers.length === 0) {
                        alert('No teachers available. Please approve teacher registrations first.');
                        return;
                    }

                    // Populate course dropdown
                    const courseSelect = document.getElementById('assignCourseSelect');
                    courseSelect.innerHTML = '<option value="">Select a course</option>';
                    courses.forEach(course => {
                        courseSelect.innerHTML += `<option value="${course.id}">${course.courseCode}: ${course.courseName}</option>`;
                    });

                    // Populate teacher dropdown
                    const teacherSelect = document.getElementById('assignTeacherSelect');
                    teacherSelect.innerHTML = '<option value="">Select a teacher</option>';
                    teachers.forEach(teacher => {
                        teacherSelect.innerHTML += `<option value="${teacher.id}">${teacher.fullName} (${teacher.department})</option>`;
                    });

                    // Show the modal
                    new bootstrap.Modal(document.getElementById('assignTeacherModal')).show();
                } catch (error) {
                    console.error('Error loading assign teacher modal:', error);
                    alert('Error loading teacher assignment data.');
                }
            }

            async function assignTeacherToCourse() {
                const courseId = document.getElementById('assignCourseSelect').value;
                const teacherId = document.getElementById('assignTeacherSelect').value;

                if (!courseId || !teacherId) {
                    alert('Please select both a course and a teacher.');
                    return;
                }

                console.log('Assigning teacher:', teacherId, 'to course:', courseId);

                try {
                    // Get current course details
                    const coursesResponse = await fetch('/api/courses/all');
                    if (!coursesResponse.ok) {
                        throw new Error('Failed to load courses');
                    }

                    const courses = await coursesResponse.json();
                    const selectedCourse = courses.find(c => c.id == courseId);

                    if (!selectedCourse) {
                        alert('Selected course not found.');
                        return;
                    }

                    // Update course with new teacher (this will trigger email notifications automatically)
                    const params = new URLSearchParams();
                    params.append('courseId', courseId);
                    params.append('courseCode', selectedCourse.courseCode);
                    params.append('courseName', selectedCourse.courseName);
                    params.append('teacherId', teacherId);
                    params.append('credits', selectedCourse.credits);
                    params.append('department', selectedCourse.department || 'Computer Science');
                    params.append('maxStudents', selectedCourse.maxStudents || '50');

                    const updateResponse = await fetch('/api/courses/update', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: params
                    });

                    if (updateResponse.ok) {
                        const result = await updateResponse.json();
                        if (result.success) {
                            // Close modal
                            const modal = bootstrap.Modal.getInstance(document.getElementById('assignTeacherModal'));
                            if (modal) modal.hide();

                            alert('✅ Teacher assigned successfully! Email notifications have been sent.');

                            // Refresh the courses table
                            loadCourses();
                            updateDashboardStats();
                        } else {
                            alert('Error assigning teacher: ' + result.message);
                        }
                    } else {
                        alert('Error assigning teacher: Server error');
                    }
                } catch (error) {
                    console.error('Error assigning teacher:', error);
                    alert('Error assigning teacher: ' + error.message);
                }
            }

            function showReportsModal() {
                const courses = JSON.parse(localStorage.getItem('courses') || '[]');
                const approvedUsers = JSON.parse(localStorage.getItem('approvedUsers') || '[]');
                const teachers = approvedUsers.filter(u => u.role === 'teacher');
                const students = approvedUsers.filter(u => u.role === 'student');

                let report = 'System Reports\n\n';
                report += `Total Courses: ${courses.length}\n`;
                report += `Total Teachers: ${teachers.length}\n`;
                report += `Total Students: ${students.length}\n`;
                report += `Total Enrollments: ${courses.reduce((sum, course) => sum + course.students.length, 0)}\n\n`;

                report += 'Course Statistics:\n';
                courses.forEach(course => {
                    report += `${course.code}: ${course.students.length} students\n`;
                });

                alert(report);
            }

            async function showSystemSettingsModal() {
                try {
                    console.log('⚙️ Loading system settings from database...');

                    // Fetch current settings from backend
                    const response = await fetch('/api/system/settings', {
                        method: 'GET'
                    });

                    let settings = {};
                    if (response.ok) {
                        settings = await response.json();
                        console.log('✅ Settings loaded from database:', settings);
                    } else {
                        console.warn('⚠️ Failed to load settings from database, using defaults');
                    }

                    // Populate the modal with current settings
                    document.getElementById('maxStudentsPerCourse').value = settings.max_students_per_course || '';
                    document.getElementById('registrationEnabled').checked = settings.registration_enabled !== false;
                    document.getElementById('autoApproveTeachers').checked = settings.auto_approve_teachers || false;
                    document.getElementById('autoApproveStudents').checked = settings.auto_approve_students || false;
                    document.getElementById('darkMode').checked = settings.dark_mode || false;
                    document.getElementById('maintenanceMode').checked = settings.maintenance_mode || false;

                    // Show the modal
                    new bootstrap.Modal(document.getElementById('systemSettingsModal')).show();

                } catch (error) {
                    console.error('Error loading system settings:', error);
                    alert('❌ Error loading system settings: ' + error.message);
                }
            }

            async function saveSystemSettings() {
                try {
                    console.log('💾 Saving system settings to database...');

                    const maxStudents = document.getElementById('maxStudentsPerCourse').value;
                    const registrationEnabled = document.getElementById('registrationEnabled').checked;
                    const autoApproveTeachers = document.getElementById('autoApproveTeachers').checked;
                    const autoApproveStudents = document.getElementById('autoApproveStudents').checked;
                    const darkMode = document.getElementById('darkMode').checked;
                    const maintenanceMode = document.getElementById('maintenanceMode').checked;

                    console.log('Settings to save:', {
                        maxStudents, registrationEnabled, autoApproveTeachers,
                        autoApproveStudents, darkMode, maintenanceMode
                    });

                    // Prepare form data for backend API
                    const params = new URLSearchParams();
                    if (maxStudents && maxStudents !== '') {
                        params.append('maxStudentsPerCourse', maxStudents);
                    }
                    if (registrationEnabled) params.append('registrationEnabled', 'true');
                    if (autoApproveTeachers) params.append('autoApproveTeachers', 'true');
                    if (autoApproveStudents) params.append('autoApproveStudents', 'true');
                    if (darkMode) params.append('darkMode', 'true');
                    if (maintenanceMode) params.append('maintenanceMode', 'true');
                    params.append('updatedBy', 'admin');

                    // Save to backend API
                    const response = await fetch('/api/system/settings', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                        },
                        body: params.toString()
                    });

                    if (response.ok) {
                        const result = await response.json();
                        console.log('✅ Settings saved successfully:', result);

                        if (result.success) {
                            // Apply theme immediately
                            applyTheme(darkMode);

                            // Close modal
                            const modal = bootstrap.Modal.getInstance(document.getElementById('systemSettingsModal'));
                            if (modal) modal.hide();

                            // Show success message
                            alert('✅ System settings updated successfully!');

                            // Show specific feedback for important settings
                            if (maintenanceMode) {
                                alert('⚠️ MAINTENANCE MODE ENABLED\nThe system is now in maintenance mode. Regular users will be blocked from accessing the system.');
                            }

                        } else {
                            alert('❌ Failed to save settings: ' + result.message);
                        }
                    } else {
                        const errorText = await response.text();
                        console.error('❌ Server error:', errorText);
                        alert('❌ Failed to save settings: Server error ' + response.status);
                    }

                } catch (error) {
                    console.error('Error saving system settings:', error);
                    alert('❌ Error saving system settings: ' + error.message);
                }
            }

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

            function toggleDarkMode() {
                const body = document.body;
                const isCurrentlyDark = body.classList.contains('dark-mode');
                const newDarkMode = !isCurrentlyDark;

                applyTheme(newDarkMode);
            }

            // This function is replaced by the database-version above

            function showApprovalModal() {
                showUserApproval();
            }

            async function approveUser(userId) {
                try {
                    console.log('Approving user:', userId);

                    // Call backend API to approve user in database
                    const params = new URLSearchParams();
                    params.append('userId', userId);
                    params.append('adminUsername', 'admin');

                    const response = await fetch('/api/admin/approve-user', {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded'
                        },
                        body: params
                    });

                    if (!response.ok) {
                        throw new Error('Failed to approve user in database');
                    }

                    const result = await response.json();

                    if (result.success) {
                        // Refresh the lists from database
                        loadPendingUsers();
                        loadApprovedUsers();
                        updateDashboardStats();

                        alert(`✅ User approved successfully! ${result.message}`);
                    } else {
                        alert('Error: ' + result.message);
                    }

                } catch (error) {
                    console.error('Error approving user:', error);
                    alert('Error approving user: ' + error.message);
                }
            }

            async function rejectUser(userId) {
                if (confirm('Are you sure you want to reject this user?')) {
                    try {
                        const params = new URLSearchParams();
                        params.append('userId', userId);

                        const response = await fetch('/api/admin/reject-user', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded'
                            },
                            body: params
                        });

                        if (response.ok) {
                            const result = await response.json();

                            // Refresh the lists
                            loadPendingUsers();
                            updateDashboardStats();
                        } else {
                            alert('Error rejecting user');
                        }
                    } catch (error) {
                        console.error('Error rejecting user:', error);
                        alert('Error rejecting user: ' + error.message);
                    }
                }
            }

            async function loadApprovedUsers() {
                try {
                    const response = await fetch('/api/admin/all-users');
                    let allUsers = [];

                    if (response.ok) {
                        allUsers = await response.json();
                        // Filter for approved users only
                        const approvedUsers = allUsers.filter(user => user.status === 'approved');

                        const container = document.getElementById('approvedUsersList');

                        if (approvedUsers.length === 0) {
                            container.innerHTML = '<p class="text-muted">No approved users found.</p>';
                            return;
                        }

                        let html = '<div class="table-responsive"><table class="table table-striped"><thead><tr><th>Name</th><th>Username</th><th>Role</th><th>Email</th><th>Department</th><th>Approved Date</th><th>Actions</th></tr></thead><tbody>';

                        approvedUsers.forEach(user => {
                            let date = 'N/A';
                            if (user.approvedDate) {
                                try {
                                    let parsedDate;
                                    if (Array.isArray(user.approvedDate) && user.approvedDate.length >= 3) {
                                        parsedDate = new Date(user.approvedDate[0], user.approvedDate[1] - 1, user.approvedDate[2]);
                                    } else {
                                        parsedDate = new Date(user.approvedDate);
                                    }
                                    if (!isNaN(parsedDate.getTime())) {
                                        date = parsedDate.toLocaleDateString();
                                    } else {
                                        date = 'Invalid Date';
                                    }
                                } catch (e) {
                                    console.warn('Failed to parse approvedDate for approved user:', user.approvedDate, e);
                                    date = 'Parse Error';
                                }
                            }
                            html += `
                            <tr>
                                <td>${user.fullName}</td>
                                <td>${user.username}</td>
                                <td><span class="badge bg-${user.role === 'admin' ? 'danger' : user.role === 'teacher' ? 'info' : 'success'}">${user.role}</span></td>
                                <td>${user.email}</td>
                                <td>${user.department}</td>
                                <td>${date}</td>
                                <td>
                                    ${user.role !== 'admin' ? `<button class="btn btn-sm btn-warning" onclick="deactivateUser('${user.id}')">Deactivate</button>` : '<span class="text-muted">Protected</span>'}
                                </td>
                            </tr>
                        `;
                        });

                        html += '</tbody></table></div>';
                        container.innerHTML = html;
                    } else {
                        const container = document.getElementById('approvedUsersList');
                        container.innerHTML = '<p class="text-danger">Error loading approved users.</p>';
                    }
                } catch (error) {
                    console.error('Error loading approved users:', error);
                    const container = document.getElementById('approvedUsersList');
                    container.innerHTML = '<p class="text-danger">Error loading approved users.</p>';
                }
            }

            // Initialize dashboard when page loads
            document.addEventListener('DOMContentLoaded', function () {
                console.log('Page loaded, initializing dashboard...');
                updateDashboardStats();
                loadCourses();
            });

            // System Reset Function - moved here to be globally accessible
            async function resetSystem() {
                console.log('🔴 resetSystem() function called from UI');
                console.log('Event target:', event ? event.target : 'no event');

                if (confirm('⚠️ DANGER ZONE ⚠️\n\nThis will permanently delete ALL data from the database:\n- All courses\n- All students\n- All teachers\n- All announcements\n\nOnly admin accounts will remain.\n\nThis action CANNOT be undone!\n\nAre you absolutely sure you want to proceed?')) {
                    console.log('✅ User confirmed reset operation');
                    try {
                        // Show loading indicator
                        const originalText = event && event.target ? event.target.textContent : 'Reset System';
                        if (event && event.target) {
                            event.target.textContent = 'Resetting...';
                            event.target.disabled = true;
                        }

                        // Call backend API to reset database
                        console.log('🚀 Making API call to /api/admin/system-reset');
                        console.log('Request headers:', {
                            'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                        });
                        console.log('Request body:', 'confirmReset=true');

                        const response = await fetch('/api/admin/system-reset', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
                            },
                            body: 'confirmReset=true'
                        });

                        console.log('📄 Response received:', response);
                        console.log('Response status:', response.status);
                        console.log('Response ok:', response.ok);

                        if (response.ok) {
                            const result = await response.json();
                            console.log('📋 Response data:', result);
                            if (result.success) {
                                alert('✅ System reset completed successfully!\n\nAll data has been cleared from the database.\nOnly admin accounts remain.\n\nThe page will now reload.');

                                // Reload page to reflect changes
                                window.location.reload();
                            } else {
                                alert('❌ System reset failed: ' + result.message);
                            }
                        } else {
                            const errorText = await response.text();
                            console.error('❌ Server error response:', errorText);
                            alert('❌ System reset failed: Server error ' + response.status + '\n' + errorText);
                        }

                    } catch (error) {
                        console.error('Error during system reset:', error);
                        alert('❌ System reset failed: ' + error.message);
                    } finally {
                        // Restore button state
                        if (event && event.target) {
                            event.target.textContent = originalText;
                            event.target.disabled = false;
                        }
                    }
                } else {
                    console.log('❌ User cancelled reset operation');
                }
            }


        </script>

        <!-- Add Course Modal -->
        <div class="modal fade" id="addCourseModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">Add New Course</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <form id="courseForm">
                            <div class="mb-3">
                                <label for="courseCode" class="form-label">Course Code</label>
                                <input type="text" class="form-control" id="courseCode" required>
                            </div>
                            <div class="mb-3">
                                <label for="courseTitle" class="form-label">Course Title</label>
                                <input type="text" class="form-control" id="courseTitle" required>
                            </div>
                            <div class="mb-3">
                                <label for="courseDescription" class="form-label">Course Description</label>
                                <textarea class="form-control" id="courseDescription" rows="3"
                                    placeholder="Enter course description (optional)"></textarea>
                            </div>
                            <div class="mb-3">
                                <label for="courseTeacher" class="form-label">Assign Teacher</label>
                                <select class="form-select" id="courseTeacher" required>
                                    <option value="">Select Teacher</option>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label for="courseCredits" class="form-label">Credits</label>
                                <input type="number" class="form-control" id="courseCredits" min="1" max="6" required>
                            </div>
                        </form>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-primary" onclick="addCourse()">Add Course</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Assign Teacher Modal -->
        <div class="modal fade" id="assignTeacherModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="fas fa-chalkboard-teacher"></i> Assign Teacher to Course
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="assignCourseSelect" class="form-label">
                                <i class="fas fa-book"></i> Select Course
                            </label>
                            <select class="form-select" id="assignCourseSelect" required>
                                <option value="">Select a course</option>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label for="assignTeacherSelect" class="form-label">
                                <i class="fas fa-user-tie"></i> Select Teacher
                            </label>
                            <select class="form-select" id="assignTeacherSelect" required>
                                <option value="">Select a teacher</option>
                            </select>
                        </div>

                        <div class="alert alert-info">
                            <i class="fas fa-info-circle"></i>
                            <strong>Note:</strong> This will replace the current teacher assignment for the selected
                            course.
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-primary" onclick="assignTeacherToCourse()">
                            <i class="fas fa-link"></i> Assign Teacher
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- System Settings Modal -->
        <div class="modal fade" id="systemSettingsModal" tabindex="-1">
            <div class="modal-dialog modal-lg">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title">
                            <i class="fas fa-cogs"></i> System Settings
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="maxStudentsPerCourse" class="form-label">
                                        <i class="fas fa-users"></i> Max Students per Course
                                    </label>
                                    <input type="number" class="form-control" id="maxStudentsPerCourse"
                                        placeholder="Leave empty for no limit" min="1" max="100">
                                    <small class="text-muted">Leave empty to remove limit</small>
                                </div>

                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="registrationEnabled">
                                        <label class="form-check-label" for="registrationEnabled">
                                            <i class="fas fa-user-plus"></i> Enable New User Registrations
                                        </label>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="autoApproveTeachers">
                                        <label class="form-check-label" for="autoApproveTeachers">
                                            <i class="fas fa-chalkboard-teacher"></i> Auto-approve Teacher Registrations
                                        </label>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="autoApproveStudents">
                                        <label class="form-check-label" for="autoApproveStudents">
                                            <i class="fas fa-user-graduate"></i> Auto-approve Student Registrations
                                        </label>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="darkMode">
                                        <label class="form-check-label" for="darkMode">
                                            <i class="fas fa-moon"></i> Dark Mode
                                        </label>
                                    </div>
                                    <small class="text-muted">Switch between light and dark themes</small>
                                </div>

                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" id="maintenanceMode">
                                        <label class="form-check-label" for="maintenanceMode">
                                            <i class="fas fa-tools"></i> System Maintenance Mode
                                        </label>
                                    </div>
                                    <small class="text-muted text-danger">This will disable all user access</small>
                                </div>

                                <div class="alert alert-info">
                                    <i class="fas fa-info-circle"></i>
                                    <strong>Note:</strong> Changes will take effect immediately after saving.
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="button" class="btn btn-primary" onclick="saveSystemSettings()">
                            <i class="fas fa-save"></i> Save Settings
                        </button>
                    </div>
                </div>
            </div>
        </div>

    </body>

    </html>