@echo off
echo Compiling Java files...

REM Create directories
if not exist "target\classes" mkdir target\classes
if not exist "target\lib" mkdir target\lib

REM Download dependencies (simplified approach)
echo Downloading dependencies...
curl -o target\lib\servlet-api.jar https://repo1.maven.org/maven2/javax/servlet/javax.servlet-api/4.0.1/javax.servlet-api-4.0.1.jar
curl -o target\lib\jsp-api.jar https://repo1.maven.org/maven2/javax/servlet/jsp/javax.servlet.jsp-api/2.3.3/javax.servlet.jsp-api-2.3.3.jar
curl -o target\lib\jstl.jar https://repo1.maven.org/maven2/javax/servlet/jstl/1.2/jstl-1.2.jar
curl -o target\lib\jackson-databind.jar https://repo1.maven.org/maven2/com/fasterxml/jackson/core/jackson-databind/2.15.2/jackson-databind-2.15.2.jar
curl -o target\lib\jackson-core.jar https://repo1.maven.org/maven2/com/fasterxml/jackson/core/jackson-core/2.15.2/jackson-core-2.15.2.jar
curl -o target\lib\jackson-annotations.jar https://repo1.maven.org/maven2/com/fasterxml/jackson/core/jackson-annotations/2.15.2/jackson-annotations-2.15.2.jar
curl -o target\lib\jackson-datatype-jsr310.jar https://repo1.maven.org/maven2/com/fasterxml/jackson/datatype/jackson-datatype-jsr310/2.15.2/jackson-datatype-jsr310-2.15.2.jar
curl -o target\lib\jbcrypt.jar https://repo1.maven.org/maven2/org/mindrot/jbcrypt/0.4/jbcrypt-0.4.jar
curl -o target\lib\mail.jar https://repo1.maven.org/maven2/com/sun/mail/javax.mail/1.6.2/javax.mail-1.6.2.jar
curl -o target\lib\activation.jar https://repo1.maven.org/maven2/javax/activation/activation/1.1.1/activation-1.1.1.jar

REM Set classpath
set CLASSPATH=target\classes;target\lib\*

REM Compile Java files
echo Compiling Java source files...
javac -cp "%CLASSPATH%" -d target\classes src\main\java\com\coursemanagement\model\*.java
javac -cp "%CLASSPATH%" -d target\classes src\main\java\com\coursemanagement\dao\*.java
javac -cp "%CLASSPATH%" -d target\classes src\main\java\com\coursemanagement\service\*.java
javac -cp "%CLASSPATH%" -d target\classes src\main\java\com\coursemanagement\filter\*.java
javac -cp "%CLASSPATH%" -d target\classes src\main\java\com\coursemanagement\servlet\*.java

if %ERRORLEVEL% NEQ 0 (
    echo Compilation failed!
    pause
    exit /b 1
)

echo Compilation successful!
echo Starting embedded Jetty server...

REM Download Jetty
curl -o target\lib\jetty-server.jar https://repo1.maven.org/maven2/org/eclipse/jetty/jetty-server/9.4.44.v20210927/jetty-server-9.4.44.v20210927.jar
curl -o target\lib\jetty-servlet.jar https://repo1.maven.org/maven2/org/eclipse/jetty/jetty-servlet/9.4.44.v20210927/jetty-servlet-9.4.44.v20210927.jar
curl -o target\lib\jetty-webapp.jar https://repo1.maven.org/maven2/org/eclipse/jetty/jetty-webapp/9.4.44.v20210927/jetty-webapp-9.4.44.v20210927.jar
curl -o target\lib\jetty-util.jar https://repo1.maven.org/maven2/org/eclipse/jetty/jetty-util/9.4.44.v20210927/jetty-util-9.4.44.v20210927.jar

echo Server will start on http://localhost:8080
echo Press Ctrl+C to stop the server
pause
