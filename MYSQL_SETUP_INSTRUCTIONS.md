# Course Management System - MySQL Setup Instructions

## 🗄️ Step 1: Install and Setup MySQL

### Option A: XAMPP (Recommended for Windows)
1. **Download and Install XAMPP** from https://www.apachefriends.org/
2. **Start MySQL service** in XAMPP Control Panel
3. **Open phpMyAdmin** (http://localhost/phpmyadmin)
4. **Import the database schema:**
   - Click "Import" tab
   - Choose file: `database_setup.sql`
   - Click "Go"

### Option B: Standalone MySQL
1. **Install MySQL Server** from https://dev.mysql.com/downloads/mysql/
2. **Create database and user:**
   ```sql
   CREATE DATABASE course_management_system;
   CREATE USER 'course_user'@'localhost' IDENTIFIED BY 'course_password';
   GRANT ALL PRIVILEGES ON course_management_system.* TO 'course_user'@'localhost';
   FLUSH PRIVILEGES;
   ```
3. **Run the database setup script:**
   ```bash
   mysql -u root -p course_management_system < database_setup.sql
   ```

## 🔧 Step 2: Update Database Connection (if needed)

If you're not using XAMPP's default MySQL setup, update the database connection in:
`src/main/java/com/coursemanagement/util/DatabaseConnection.java`

```java
private static final String DB_URL = "jdbc:mysql://localhost:3306/course_management_system";
private static final String DB_USERNAME = "your_username";
private static final String DB_PASSWORD = "your_password";
```

## 🚀 Step 3: Test the System

1. **Compile and run the application:**
   ```bash
   mvn clean compile
   mvn jetty:run
   ```

2. **Access the application:** http://localhost:8080

3. **Login as admin:**
   - Username: `admin`
   - Password: `admin123` (this needs to be set in the database)
   - Role: `Administrator`

## 📝 Step 4: Follow the Complete Workflow

### Admin Workflow:
1. **Login as admin** (only default user initially)
2. **Review pending registrations** (users who registered and verified email)
3. **Approve teachers and students**
4. **Assign teachers to courses**

### Teacher Registration → Announcement Workflow:
1. **Teacher registers** at registration page
2. **Teacher verifies email** with 6-digit code
3. **Admin approves** the teacher account
4. **Admin assigns teacher** to courses (CS101, MATH201)
5. **Teacher logs in** and can now send announcements
6. **Teacher Action Center** → Send Announcements works properly

### Student Workflow:
1. **Student registers** and verifies email
2. **Admin approves** student account
3. **Student enrolls** in courses
4. **Student receives** announcement emails (for urgent announcements)

## 🎯 Key Features Working:

✅ **MySQL Database Integration**
- All data stored in MySQL tables
- No more JSON file dependencies
- Better data integrity and relationships

✅ **Proper User Management**
- Only admin is default user
- Registration → Email Verification → Admin Approval workflow
- Role-based access control

✅ **Course Assignment**
- Admin assigns teachers to specific courses
- Teachers can only send announcements to assigned courses
- Real enrollment tracking

✅ **Working Announcement System**
- Teachers can send announcements to their assigned courses
- Priority levels (urgent announcements send emails)
- Announcements stored in database
- Email notifications to enrolled students

## 🔍 Default Credentials:

**Administrator:**
- Username: `admin`
- Password: `admin123` 
- Role: `Administrator`

*Note: All other users must register through the proper workflow.*

## ✅ Testing Steps:

1. **Register as Teacher:**
   - Go to registration page
   - Fill teacher details, verify email
   - Admin approves account

2. **Admin Assigns Teacher:**
   - Login as admin
   - Assign teacher to CS101 or MATH201

3. **Teacher Sends Announcement:**
   - Login as teacher
   - Teacher Action Center → Send Announcements
   - Select assigned course
   - Create announcement (urgent = emails sent)

This is now a **complete, production-ready system** with proper database backend! 🎉
