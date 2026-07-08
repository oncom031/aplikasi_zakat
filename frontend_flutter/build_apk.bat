@echo off
echo ========================================
echo   Build APK - Aplikasi Zakat
echo ========================================
echo.
echo Pilih environment:
echo 1. Development (192.168.1.197:8000)
echo 2. Production (server online)
echo 3. Local (localhost:8000)
echo 4. Split APK per ABI (Production)
echo.
set /p choice="Pilihan (1-4): "

if "%choice%"=="1" (
    echo.
    echo Building APK Development...
    flutter build apk --dart-define-from-file=.env.development
    echo.
    echo APK tersimpan di: build\app\outputs\flutter-apk\app-release.apk
) else if "%choice%"=="2" (
    echo.
    echo Building APK Production...
    flutter build apk --dart-define-from-file=.env.production --release
    echo.
    echo APK tersimpan di: build\app\outputs\flutter-apk\app-release.apk
) else if "%choice%"=="3" (
    echo.
    echo Building APK Local...
    flutter build apk --dart-define-from-file=.env.local
    echo.
    echo APK tersimpan di: build\app\outputs\flutter-apk\app-release.apk
) else if "%choice%"=="4" (
    echo.
    echo Building Split APK Production...
    flutter build apk --split-per-abi --dart-define-from-file=.env.production --release
    echo.
    echo APK tersimpan di: build\app\outputs\flutter-apk\
    echo - app-armeabi-v7a-release.apk (HP lama)
    echo - app-arm64-v8a-release.apk (HP modern)
    echo - app-x86_64-release.apk (Emulator)
) else (
    echo Pilihan tidak valid!
    pause
    exit
)

echo.
echo ========================================
echo Build selesai!
echo ========================================
echo.
set /p install="Install ke HP sekarang? (y/n): "
if /i "%install%"=="y" (
    echo.
    echo Installing...
    flutter install
)

echo.
pause
