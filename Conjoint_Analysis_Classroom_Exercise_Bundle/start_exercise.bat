@echo off
echo 🚀 Conjoint Analysis Classroom Exercise Server
echo.
echo 📱 Starting server at http://localhost:8080
echo 📋 Student Survey: http://localhost:8080/HTML_Apps/student_survey.html
echo 📊 Instructor Dashboard: http://localhost:8080/HTML_Apps/instructor_dashboard.html
echo.
echo 🎯 Instructions:
echo    1. Share the Student Survey URL with your class
echo    2. Open the Instructor Dashboard to view results
echo    3. Press Ctrl+C to stop the server
echo.
echo 🔄 Starting server...
echo.

python -m http.server 8080
pause
