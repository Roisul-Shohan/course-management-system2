# Course Management System

A comprehensive web-based course management system with email verification, admin approval workflow, and notification features.

## Features

### 🔐 Authentication & Authorization
- **Email Verification**: Users must verify their email address during registration
- **Admin Approval**: All registrations require administrator approval
- **Role-based Access**: Admin, Teacher, and Student roles with different permissions
- **Secure Login**: Password hashing with BCrypt

### 📧 Email Notifications
- **Registration Verification**: 6-digit verification codes sent via email
- **Welcome Emails**: Sent automatically when admin approves users
- **Teacher Assignment**: Notifications when teachers are assigned to courses
- **Course Announcements**: Students receive email notifications for course announcements

### 👨‍💼 Admin Features
- View and manage pending user registrations (email verified users only)
- Approve or reject user accounts
- Assign teachers to courses with automatic email notifications
- View all users and their status

### 👨‍🏫 Teacher Features
- Create course announcements with priority levels (High, Medium, Low)
- Automatic email notifications sent to all enrolled students
- View previous announcements and their delivery status
- Manage assigned courses

### 👨‍🎓 Student Features
- Enroll in available courses
- Receive email notifications for course announcements
- View enrolled courses and recent announcements
- Real-time notification system

## Technology Stack

- **Backend**: Java Servlets, JSP, MySQL
- **Frontend**: HTML5, CSS3, JavaScript, Bootstrap 5
- **Email**: JavaMail API with SMTP support
- **Database**: MySQL with JDBC
- **Security**: BCrypt password hashing
- **Server**: Apache Tomcat 7+ or Jetty
- **Build Tool**: Maven

## Quick Start

### Prerequisites
- Java 8 or higher
- Maven 3.6+
- MySQL 5.7+ or XAMPP (recommended for Windows)
- Apache Tomcat 7+ or Jetty
- Gmail account with App Password (for email functionality)

### Database Setup
1. **Install MySQL** (or use XAMPP):
   - Download XAMPP from https://www.apachefriends.org/
   - Start MySQL service in XAMPP Control Panel

2. **Create Database**:
   - Open phpMyAdmin (http://localhost/phpmyadmin)
   - Import `database_setup.sql` or run:
   ```sql
   CREATE DATABASE course_management_system;
   SOURCE database_setup.sql;
   ```

3. **Update Database Connection** (if needed):
   - Edit `src/main/java/com/coursemanagement/util/DatabaseConnection.java`
   - Update DB_URL, DB_USERNAME, DB_PASSWORD as needed

## Setup Instructions

### Email Configuration
1. Open `src/main/webapp/WEB-INF/web.xml`
2. Update the email configuration parameters:
   ```xml
   <context-param>
       <param-name>email.username</param-name>
       <param-value>your-email@gmail.com</param-value>
   </context-param>
   <context-param>
       <param-name>email.password</param-name>
       <param-value>your-app-password</param-value>
   </context-param>
   ```

3. Also update `src/main/java/com/coursemanagement/service/EmailService.java`:
   ```java
   private static final String EMAIL_USERNAME = "your-email@gmail.com";
   private static final String EMAIL_PASSWORD = "your-app-password";
   ```

### Gmail App Password Setup
1. Enable 2-Factor Authentication on your Gmail account
2. Go to Google Account settings → Security → App passwords
3. Generate an app password for "Mail"
4. Use this app password in the configuration (not your regular Gmail password)

### Build and Run

#### Quick Start with Jetty (Recommended)
```bash
# Clone the repository
git clone https://github.com/Roisul-Shohan/course-management-system.git
cd course-management-system

# Build and run
mvn clean compile
mvn jetty:run
```

#### Using Tomcat
```bash
# Build WAR file
mvn clean package

# Deploy to Tomcat webapps directory
# Copy target/course-management-system-1.0.0.war to Tomcat webapps directory
```

### Access the Application
- **URL**: http://localhost:8080
- **Default Admin Login**:
  - Username: `admin`
  - Password: `admin123`
  - (Password hash is pre-configured in database_setup.sql)

## Project Structure

```
src/
├── main/
│   ├── java/com/coursemanagement/
│   │   ├── dao/           # Data Access Objects
│   │   ├── filter/        # CORS and other filters
│   │   ├── model/         # Entity classes
│   │   ├── service/       # Business logic (Email service)
│   │   └── servlet/       # HTTP request handlers
│   └── webapp/
│       ├── css/           # Stylesheets
│       ├── js/            # JavaScript files
│       ├── WEB-INF/       # Web configuration
│       ├── *.html         # Frontend pages
│       └── index.html     # Login page
```

## API Endpoints

### Authentication
- `POST /api/register` - User registration with email verification
- `POST /api/verify-email` - Email verification with code
- `POST /api/login` - User login

### Admin Operations
- `GET /api/admin/pending-users` - Get email verified pending users
- `GET /api/admin/all-users` - Get all users
- `GET /api/admin/teachers` - Get all teachers
- `POST /api/admin/approve-user` - Approve user account
- `POST /api/admin/reject-user` - Reject user account
- `POST /api/admin/assign-teacher` - Assign teacher to course

### Course Management
- `GET /api/courses/all` - Get all courses
- `GET /api/courses/teacher?teacherId=X` - Get courses by teacher
- `GET /api/courses/student?studentId=X` - Get courses by student
- `POST /api/courses/create` - Create new course
- `POST /api/courses/enroll` - Enroll student in course

### Announcements
- `GET /api/announcements/course?courseId=X` - Get course announcements
- `GET /api/announcements/teacher?teacherId=X` - Get teacher's announcements
- `POST /api/announcements/create` - Create announcement (sends emails)

## User Workflow

### Registration Process
1. User fills registration form
2. System sends 6-digit verification code to email
3. User enters verification code
4. Email is verified, account status set to "pending"
5. Admin reviews and approves/rejects account
6. Welcome email sent upon approval

### Teacher Assignment
1. Admin assigns teacher to course
2. System sends assignment notification email to teacher
3. Teacher can now manage course and create announcements

### Course Announcements
1. Teacher creates announcement for course
2. System automatically sends email to all enrolled students
3. Students can view announcements in their dashboard

## Security Features

- Password hashing with BCrypt
- Email verification requirement
- Admin approval workflow
- Session-based authentication
- CORS protection
- Input validation

## Email Templates

The system includes professional HTML email templates for:
- Email verification codes
- Welcome messages
- Teacher assignment notifications
- Course announcements

## Troubleshooting

### Database Issues
- Ensure MySQL is running and database is created
- Check database connection settings in DatabaseConnection.java
- Verify user has proper permissions on the database

### Email Issues
- Ensure Gmail App Password is correctly configured
- Check firewall settings for SMTP port 587
- Verify Gmail account has 2FA enabled

### Build Issues
- Ensure Java 8+ and Maven are properly installed
- Check internet connection for dependency downloads
- Clear Maven cache: `mvn clean`

### Runtime Issues
- Verify server is running on correct port (8080)
- Check application logs for detailed error messages
- Ensure all required dependencies are in classpath
- For Jetty: Make sure port 8080 is not in use by another application

## 🚀 Live Demo

**🎯 [View Live Demo](https://course-management-system-demo.herokuapp.com)** (Deployed on Heroku)

*Note: Demo may take a few seconds to load on first visit as the server wakes up.*

### Demo Status: 🔄 Deploying
The live demo is currently being deployed. To deploy your own instance:

1. **Fork this repository**
2. **Deploy to Railway** (Free & Easy):
   - Sign up at [Railway.app](https://railway.app)
   - Connect your GitHub fork
   - Add MySQL database
   - Set environment variables for email
   - Get your live URL instantly!

3. **Or deploy to Heroku**:
   - Follow the deployment guide below
   - Use free tier for demo purposes

### Demo Credentials
- **Admin**: username: `admin`, password: `admin123`
- **Teacher**: Register a new teacher account and get admin approval
- **Student**: Register a new student account and get admin approval

## Deployment Guide

### Deploy to Railway (Recommended for Demo)

1. **Sign up** at [Railway.app](https://railway.app)
2. **Connect your GitHub repository**
3. **Add MySQL Database**:
   - Go to your project dashboard
   - Click "Add Plugin" → "Database" → "MySQL"
4. **Set Environment Variables**:
   - `DB_URL`: Copy from Railway MySQL connection string
   - `DB_USERNAME`: Copy from Railway MySQL credentials
   - `DB_PASSWORD`: Copy from Railway MySQL credentials
   - `EMAIL_USERNAME`: Your Gmail address
   - `EMAIL_PASSWORD`: Your Gmail App Password
5. **Deploy**: Railway will automatically build and deploy from your GitHub repo
6. **Access**: Use the generated URL to access your live application

### Deploy to Heroku

1. **Install Heroku CLI**
2. **Login**: `heroku login`
3. **Create app**: `heroku create your-app-name`
4. **Add MySQL**: `heroku addons:create jawsdb:kitefin`
5. **Set environment variables**:
   ```bash
   heroku config:set EMAIL_USERNAME=your-gmail@gmail.com
   heroku config:set EMAIL_PASSWORD=your-app-password
   ```
6. **Deploy**: `git push heroku main`
7. **Open**: `heroku open`

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes with proper testing
4. Submit pull request

## License

This project is licensed under the MIT License.
#   c o u r s e - m a n a g e m e n t - s y s t e m 2 
 
 "# course-management-system" 
