# Course Management System - Apache Tomcat Deployment Guide

## Overview
This guide will help you deploy the Course Management System on Apache Tomcat, which is required for your course assignment.

## Prerequisites
- Java 8 or higher (already installed on your system)
- Apache Maven (needs to be installed)
- Apache Tomcat 10.x (needs to be installed)

## Step 1: Install Apache Maven

### Download Maven
1. Go to: https://maven.apache.org/download.cgi
2. Download the latest binary zip archive (e.g., `apache-maven-3.9.6-bin.zip`)

### Install Maven
1. Extract the downloaded zip file
2. Copy the extracted folder to `C:\Program Files\Apache\maven`
3. Add Maven to your system PATH:
   - Open System Properties → Advanced → Environment Variables
   - Edit the "Path" variable
   - Add: `C:\Program Files\Apache\maven\bin`
   - Click OK and restart PowerShell

### Verify Maven Installation
```powershell
mvn -version
```

## Step 2: Install Apache Tomcat

### Download Tomcat
1. Go to: https://tomcat.apache.org/download-10.cgi
2. Download the Windows zip file (e.g., `apache-tomcat-10.1.17-windows-x64.zip`)

### Install Tomcat
1. Extract the downloaded zip file
2. Copy the extracted folder to `C:\Program Files\Apache\Tomcat`

### Verify Tomcat Installation
```powershell
C:\Program Files\Apache\Tomcat\bin\version.bat
```

## Step 3: Build and Deploy the Application

### Option A: Use the Automated Script (Recommended)
```powershell
.\setup-tomcat.ps1
```

### Option B: Manual Steps

#### 1. Build the Project
```powershell
mvn clean package
```

#### 2. Deploy to Tomcat
```powershell
Copy-Item "target\course-management-system-1.0.0.war" "C:\Program Files\Apache\Tomcat\webapps\"
```

#### 3. Start Tomcat
```powershell
C:\Program Files\Apache\Tomcat\bin\startup.bat
```

## Step 4: Access the Application

Once Tomcat is running, access your application at:
```
http://localhost:8080/course-management-system-1.0.0/
```

## Demo Login Credentials

| Role | Username | Password |
|------|----------|----------|
| Admin | admin | admin123 |
| Teacher | teacher1 | teacher123 |
| Student | student1 | student123 |

## Application Features

### Admin Dashboard
- View all courses and statistics
- Manage course registrations
- Add new courses
- Assign teachers to courses

### Teacher Dashboard
- View assigned courses
- See student lists for courses
- Create assignments
- Grade submissions

### Student Dashboard
- View enrolled courses
- Check grades and GPA
- See upcoming events
- Course management

## Troubleshooting

### Common Issues

#### 1. Maven not found
- Ensure Maven is added to PATH
- Restart PowerShell after adding to PATH

#### 2. Tomcat won't start
- Check if port 8080 is already in use
- Ensure Java is properly installed
- Check Tomcat logs in `C:\Program Files\Apache\Tomcat\logs`

#### 3. Application not accessible
- Verify Tomcat is running
- Check if WAR file is deployed correctly
- Ensure correct URL: `http://localhost:8080/course-management-system-1.0.0/`

#### 4. Build errors
- Ensure all dependencies are available
- Check Java version compatibility
- Verify Maven installation

### Useful Commands

```powershell
# Check Java version
java -version

# Check Maven version
mvn -version

# Build project
mvn clean package

# Start Tomcat
C:\Program Files\Apache\Tomcat\bin\startup.bat

# Stop Tomcat
C:\Program Files\Apache\Tomcat\bin\shutdown.bat

# Check Tomcat status
netstat -an | findstr :8080
```

## Project Structure

```
CourseManagementSystem/
├── src/
│   └── main/
│       ├── java/                    # Java source code
│       ├── resources/               # Configuration files
│       └── webapp/                  # Web application files
│           ├── WEB-INF/
│           │   └── web.xml          # Deployment descriptor
│           ├── index.html           # Login page
│           ├── admin.html           # Admin dashboard
│           ├── teacher.html         # Teacher dashboard
│           └── student.html         # Student dashboard
├── target/                          # Build output
├── pom.xml                          # Maven configuration
├── setup-tomcat.ps1                 # Automated setup script
└── TOMCAT_DEPLOYMENT_GUIDE.md       # This guide
```

## Technical Details

- **Java Version**: 8 or higher
- **Servlet API**: 4.0.1
- **JSP API**: 2.3.3
- **Tomcat Version**: 10.x
- **Maven Version**: 3.6 or higher
- **Database**: MySQL (optional, not required for demo)

## Support

If you encounter any issues:
1. Check the troubleshooting section above
2. Verify all prerequisites are installed correctly
3. Check Tomcat logs for detailed error messages
4. Ensure all file paths are correct

## Grading Checklist

Make sure your submission includes:
- [ ] Working application deployed on Tomcat
- [ ] All three user roles (Admin, Teacher, Student) functional
- [ ] Proper login authentication
- [ ] Responsive web interface
- [ ] Course management features
- [ ] Documentation (this guide)

---

**Good luck with your assignment!** 🎓
