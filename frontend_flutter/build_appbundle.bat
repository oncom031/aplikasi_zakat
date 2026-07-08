@echo off
echo ========================================
echo   Build App Bundle - Aplikasi Zakat
echo   (untuk upload ke Google Play Store)
echo ========================================
echo.
echo Pilih environment:
echo 1. Production
echo 2. Development
echo.
set /p choice="Pilihan (1-2): "

if "%choice%"=="1" (
    echo.
    echo Building App Bundle Production...
    flutter build appbundle --dart-define-from-file=.env.production --release
    echo.
    echo AAB tersimpan di: build\app\outputs\bundle\release\app-release.aab
) else if "%choice%"=="2" (
    echo.
    echo Building App Bundle Development...
    flutter build appbundle --dart-define-from-file=.env.development
    echo.
    echo AAB tersimpan di: build\app\outputs\bundle\release\app-release.aab
) else (
    echo Pilihan tidak valid!
    pause
    exit
)

echo.
echo ========================================
echo Build App Bundle selesai!
echo ========================================
echo.
echo File .aab ini bisa diupload ke Google Play Console
echo untuk publikasi ke Play Store.
echo.
pause
