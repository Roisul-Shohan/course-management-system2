@echo off
echo Running Tomcat Deployment Script...
powershell -ExecutionPolicy Bypass -File "%~dp0setup-tomcat.ps1"
pause