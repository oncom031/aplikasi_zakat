@echo off
echo Running Flutter App in PRODUCTION mode...
echo Base URL: https://api.zakatapp.com/api
echo.
copy /Y .env.production .env
flutter run --release
