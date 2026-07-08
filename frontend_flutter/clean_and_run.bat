@echo off
echo Cleaning Flutter build cache...
rmdir /s /q build 2>nul
rmdir /s /q .dart_tool 2>nul
echo.
echo Running Flutter...
flutter pub get
flutter run
