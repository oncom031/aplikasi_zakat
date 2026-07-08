@echo off
echo Running Flutter App in DEVELOPMENT mode...
echo Base URL: http://192.168.1.197:8000/api
echo.
copy /Y .env.development .env
flutter run
