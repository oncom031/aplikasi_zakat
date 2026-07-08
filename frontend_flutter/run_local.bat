@echo off
echo Running Flutter App in LOCAL mode...
echo Base URL: http://127.0.0.1:8000/api
echo.
copy /Y .env.local .env
flutter run
