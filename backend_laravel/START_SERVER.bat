@echo off
echo ================================================
echo   Aplikasi Zakat - Laravel Development Server
echo ================================================
echo.
echo Starting server on http://192.168.1.197:8000
echo.
echo Server will be accessible from:
echo - Laptop: http://localhost:8000
echo - HP/Flutter: http://192.168.1.197:8000
echo.
echo Press Ctrl+C to stop the server
echo ================================================
echo.

php artisan serve --host=0.0.0.0 --port=8000
