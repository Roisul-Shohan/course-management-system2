# System Reset Functionality Documentation

## Overview
The System Reset functionality allows administrators to completely reset the Course Management System database, removing all data except admin accounts.

## System Settings Removal
The system settings functionality has been completely removed from the project. This includes:
- SystemSettings model class
- SystemSettingsServlet
- System settings UI components
- System settings database table
- All related API endpoints and JavaScript functions

The system now operates without configurable system settings. Dark mode can still be toggled via the "Toggle Dark Mode" button in the admin dashboard.

## What Gets Deleted
When the system reset is executed, the following data is permanently deleted from the MySQL database:
- ✅ **All Courses** - Every course record is removed
- ✅ **All Students** - All user accounts with role "student" are deleted
- ✅ **All Teachers** - All user accounts with role "teacher" are deleted  
- ✅ **All Announcements** - All announcement records are removed (if table exists)
- ✅ **AUTO_INCREMENT Reset** - Course table AUTO_INCREMENT is reset to 1

## What Is Preserved
- ✅ **Admin Accounts** - All user accounts with role "admin" are kept
- ✅ **Admin Status** - Admin accounts are ensured to have "approved" status

## Implementation Details

### Backend API
- **Endpoint**: `POST /api/system/reset`
- **Servlet**: `SystemResetServlet.java`
- **Parameter**: `confirmReset=true` (required for security)
- **Database Operations**: Uses transactions with rollback capability

### Frontend Interface
- **Location**: Admin Dashboard (admin.html)
- **Button**: Prominently displayed "Reset System" button with warning styling
- **Confirmation**: Multi-step confirmation with detailed warning messages
- **Visual Warnings**: Skull icon, danger colors, and warning alert box

### Security Features
1. **Double Confirmation**: User must confirm twice before proceeding
2. **Parameter Validation**: Backend requires explicit confirmation parameter
3. **Transaction Safety**: All operations wrapped in database transaction
4. **Rollback Protection**: Automatic rollback if any operation fails
5. **Admin Only**: Function only accessible from admin dashboard

## Usage Instructions

### For Administrators:
1. Access the Admin Dashboard
2. Locate the "Reset System" button (styled with warning colors)
3. Read the warning alert message carefully
4. Click "Reset System" button
5. Confirm the first warning dialog
6. Wait for the operation to complete
7. Page will automatically reload showing clean system state

### Testing the Reset:
The system reset was successfully tested and confirmed to:
- Delete 8 courses from the database
- Delete 3 non-admin users (teacher and student accounts)
- Preserve 1 admin account with approved status
- Return success confirmation to the user

## Error Handling
- Network errors are caught and displayed to user
- Database errors trigger transaction rollback
- Server errors return appropriate HTTP status codes
- User feedback provided for both success and failure scenarios

## Technical Notes
- Uses MySQL transaction with `BEGIN`, `COMMIT`, and `ROLLBACK`
- Handles missing tables gracefully (e.g., announcements table)
- Preserves admin user IDs by not resetting users AUTO_INCREMENT
- Updates localStorage on frontend for UI consistency
- Provides detailed server-side logging for troubleshooting

## Warning
⚠️ **THIS ACTION IS IRREVERSIBLE** ⚠️
The system reset permanently deletes all data from the database. There is no undo functionality. Use only when you need to completely start over with a clean system.
