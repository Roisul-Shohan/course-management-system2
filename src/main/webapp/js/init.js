// System Initialization Script
// This script ensures the system starts with only admin account

function initializeSystem() {
    console.log('Initializing Course Management System...');

    // Clear any existing data to start fresh
    localStorage.setItem('approvedUsers', JSON.stringify([]));
    localStorage.setItem('courses', JSON.stringify([]));
    localStorage.setItem('pendingUsers', JSON.stringify([]));

    // Initialize with sample data if no data exists
    if (!localStorage.getItem('courses')) {
        const sampleCourses = [
            {
                id: 1,
                code: 'CS101',
                title: 'Introduction to Computer Science',
                teacherName: 'Dr. Smith',
                credits: 3,
                description: 'Basic concepts of computer science and programming.',
                students: [
                    { id: 3, username: 'student1', fullName: 'John Student', enrollmentDate: '2024-01-15' }
                ]
            },
            {
                id: 2,
                code: 'MATH201',
                title: 'Calculus II',
                teacherName: 'Prof. Johnson',
                credits: 4,
                description: 'Advanced calculus concepts including integration and series.',
                students: []
            },
            {
                id: 3,
                code: 'ENG101',
                title: 'English Composition',
                teacherName: 'Dr. Williams',
                credits: 3,
                description: 'Writing and composition skills for academic success.',
                students: [
                    { id: 3, username: 'student1', fullName: 'John Student', enrollmentDate: '2024-01-20' }
                ]
            }
        ];
        localStorage.setItem('courses', JSON.stringify(sampleCourses));
    }

    // Initialize sample grades
    if (!localStorage.getItem('grades')) {
        const sampleGrades = {
            1: { 3: '85' }, // CS101: student1 has 85%
            3: { 3: '92' }  // ENG101: student1 has 92%
        };
        localStorage.setItem('grades', JSON.stringify(sampleGrades));
    }

    // Initialize sample assignments
    if (!localStorage.getItem('assignments')) {
        const sampleAssignments = [
            {
                id: 1,
                courseId: 1,
                title: 'Programming Assignment 1',
                description: 'Create a simple calculator program using Python',
                dueDate: '2024-02-15',
                teacherName: 'Dr. Smith'
            },
            {
                id: 2,
                courseId: 3,
                title: 'Essay on Literature',
                description: 'Write a 500-word essay on modern literature',
                dueDate: '2024-02-20',
                teacherName: 'Dr. Williams'
            }
        ];
        localStorage.setItem('assignments', JSON.stringify(sampleAssignments));
    }

    // Initialize sample announcements
    if (!localStorage.getItem('announcements')) {
        const sampleAnnouncements = [
            {
                id: 1,
                message: 'Welcome to the new semester! Please check your course materials.',
                teacherName: 'Dr. Smith',
                date: new Date().toISOString(),
                targetStudents: ['all']
            },
            {
                id: 2,
                message: 'Midterm exam scheduled for next week. Please prepare accordingly.',
                teacherName: 'Dr. Williams',
                date: new Date().toISOString(),
                targetStudents: [3]
            }
        ];
        localStorage.setItem('announcements', JSON.stringify(sampleAnnouncements));
    }

    // Initialize sample office hours
    if (!localStorage.getItem('officeHours')) {
        const sampleOfficeHours = [
            {
                id: 1,
                teacherName: 'Dr. Smith',
                date: '2024-02-10',
                time: '2:00 PM - 4:00 PM',
                location: 'Room 205, Computer Science Building'
            },
            {
                id: 2,
                teacherName: 'Dr. Williams',
                date: '2024-02-12',
                time: '10:00 AM - 12:00 PM',
                location: 'Room 301, English Department'
            }
        ];
        localStorage.setItem('officeHours', JSON.stringify(sampleOfficeHours));
    }

    console.log('System initialized with clean slate - only admin account exists');

    // Update dashboard if on admin page
    if (typeof updateDashboardStats === 'function') {
        updateDashboardStats();
    }

    // Load courses if on admin page
    if (typeof loadCourses === 'function') {
        loadCourses();
    }
}

// Auto-initialize when script loads
document.addEventListener('DOMContentLoaded', function () {
    // Only initialize if we're on the admin page AND if no data exists
    // Check if we're on the index page (login page)
    const isIndexPage = window.location.pathname.endsWith('index.html') || 
                       window.location.pathname.endsWith('/') || 
                       window.location.pathname === '';
                       
    // Don't auto-initialize if we're not on the index page
    if (!isIndexPage) {
        console.log('Not on index page, skipping auto-initialization');
        return;
    }
    
    // Check if localStorage is empty
    const approvedUsers = JSON.parse(localStorage.getItem('approvedUsers') || '[]');
    const courses = JSON.parse(localStorage.getItem('courses') || '[]');
    const pendingUsers = JSON.parse(localStorage.getItem('pendingUsers') || '[]');

    // Only initialize if there's no data at all
    if (approvedUsers.length === 0 && courses.length === 0 && pendingUsers.length === 0) {
        console.log('No data found, initializing system');
        initializeSystem();
    }
    
    // Update account counts
    if (typeof updateAccountCounts === 'function') {
        updateAccountCounts();
    }
});

// Function to reset system to initial state (can be called manually)
function resetSystem() {
    if (confirm('This will clear all data and reset the system to initial state. Only admin account will remain. Are you sure?')) {
        initializeSystem();
        alert('System has been reset to initial state.');

        // Reload page if on admin page
        if (window.location.pathname.includes('admin.html')) {
            window.location.reload();
        }
    }
}

// Export functions for use in other scripts
window.initializeSystem = initializeSystem;
window.resetSystem = resetSystem;
