// System Initialization Script
// This script ensures the system starts with only admin account

function initializeSystem() {
    console.log('Initializing Course Management System...');

    // Clear any existing data to start fresh
    localStorage.setItem('approvedUsers', JSON.stringify([]));
    localStorage.setItem('courses', JSON.stringify([]));
    localStorage.setItem('pendingUsers', JSON.stringify([]));

    // Initialize empty data structures if they don't exist
    if (!localStorage.getItem('courses')) {
        localStorage.setItem('courses', JSON.stringify([]));
    }

    if (!localStorage.getItem('grades')) {
        localStorage.setItem('grades', JSON.stringify({}));
    }

    if (!localStorage.getItem('assignments')) {
        localStorage.setItem('assignments', JSON.stringify([]));
    }

    if (!localStorage.getItem('announcements')) {
        localStorage.setItem('announcements', JSON.stringify([]));
    }

    if (!localStorage.getItem('officeHours')) {
        localStorage.setItem('officeHours', JSON.stringify([]));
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

// resetSystem function moved to admin.html for better global accessibility

// Export functions for use in other scripts
window.initializeSystem = initializeSystem;
// resetSystem is now defined in admin.html for global accessibility
