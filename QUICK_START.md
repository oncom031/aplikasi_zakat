# 🚀 Quick Start - Aplikasi Zakat

## Prerequisites
- ✅ Flutter installed
- ✅ Android device connected (23122PCD1G - Android 16)
- ✅ Backend Laravel configured
- ✅ Same WiFi network (192.168.1.197)

---

## Step 1: Start Backend (Terminal 1)
```bash
cd d:\aplikasi_zakat\backend_laravel
php artisan serve --host=192.168.1.197 --port=8000
```

**Expected output:**
```
Laravel development server started: http://192.168.1.197:8000
```

**Test backend:**
Open browser → http://192.168.1.197:8000

---

## Step 2: Run Flutter App (Terminal 2)
```bash
cd d:\aplikasi_zakat\frontend_flutter
flutter run
```

**First time only:**
```bash
flutter clean
flutter pub get
flutter run
```

**Expected:**
- App builds and installs on device
- Launches automatically
- Splash screen → Login screen

---

## Step 3: Test Login
**On device:**
1. Tap "Admin Account" card
   - Email: admin@zakat.com
   - Password: password123
2. Tap "Login"
3. Should redirect to Dashboard

**If login fails:**
- Check backend is running (Terminal 1)
- Verify device connected to WiFi
- Check logs: `flutter logs`

---

## Step 4: Quick Feature Test (2 minutes)

### Dashboard
- ✅ Stats cards visible
- ✅ Numbers load from API

### Add Transaction
1. Tap "Tambah" tab (bottom nav)
2. Fill form:
   - Nama: Test User
   - Jumlah Jiwa: 3
   - Tipe Pembayaran: Uang
   - Jenis Beras: Beras Premium
   - Infaq: 10000 (optional)
3. Check summary card at bottom:
   - Zakat calculation auto-updates
   - Total = Zakat + Infaq
4. Tap "Simpan"
5. Should redirect to transaction list

### Transaction List
- ✅ New transaction appears
- ✅ Tap to view detail

### Reports
- ✅ Tap "Laporan" tab
- ✅ Annual report loads

### Profile
- ✅ Tap "Profile" tab
- ✅ Admin sees "Kelola Jenis Beras"
- ✅ Settings editable
- ✅ Logout works

---

## 🎉 If All Above Works → App is Ready!

---

## 🐛 Troubleshooting

### Problem: "Cleartext HTTP traffic not permitted"
**Fix:**
```bash
cd frontend_flutter
flutter clean
flutter pub get
flutter run
```

### Problem: Backend not reachable
**Check:**
1. Backend running? (Terminal 1 active)
2. Same WiFi? (PC and phone)
3. IP correct? (192.168.1.197)

**Test from phone browser:**
http://192.168.1.197:8000

### Problem: App crashes on launch
**Debug:**
```bash
flutter logs | findstr "FATAL"
```

**Fix:**
1. Check model parsing errors
2. Verify dependencies: `flutter pub get`
3. Clean build: `flutter clean`

### Problem: Type casting errors
**Already fixed** with Helpers utility class.

If new models added, use:
```dart
Helpers.toDouble(json['field'])
Helpers.toInt(json['field'])
Helpers.toBool(json['field'])
```

---

## 📱 Test Account Credentials

### Admin Account
- Email: `admin@zakat.com`
- Password: `password123`
- Access: Full (settings, rice types, all features)

### Regular User Account
- Email: `user@zakat.com`
- Password: `password123`
- Access: Limited (no settings, no rice type management)

### Inactive Account (Should Not Login)
- Email: `inactive@zakat.com`
- Password: `password123`
- Expected: Login rejected with error message

---

## 🔧 Useful Commands

### Flutter
```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run on device
flutter run

# Build APK (debug)
flutter build apk --debug

# Build APK (release)
flutter build apk --release

# Check devices
flutter devices

# View logs
flutter logs
```

### ADB (Android Debug Bridge)
```bash
# List devices
adb devices

# Get Android version
adb shell getprop ro.build.version.sdk

# Test network from device
adb shell ping 192.168.1.197

# Check app permissions
adb shell dumpsys package com.example.aplikasi_zakat | findstr permission

# Restart app
adb shell am force-stop com.example.aplikasi_zakat
adb shell am start -n com.example.aplikasi_zakat/.MainActivity
```

### Laravel Backend
```bash
# Start server
php artisan serve --host=192.168.1.197 --port=8000

# Run migrations
php artisan migrate

# Seed database
php artisan db:seed

# Clear cache
php artisan cache:clear
php artisan config:clear
php artisan route:clear

# List routes
php artisan route:list | findstr api/v1
```

---

## 📊 Configuration Summary

### Android Support
- **Min SDK:** 29 (Android 10)
- **Target SDK:** 35 (Android 16)
- **Compile SDK:** 35
- **Coverage:** ~98% of active devices

### Permissions
- ✅ INTERNET (auto-granted)
- ✅ ACCESS_NETWORK_STATE (auto-granted)
- ⚠️ Storage permissions (future - requires runtime request)

### Network
- ✅ HTTP allowed for 192.168.1.197 (local dev)
- ✅ HTTPS enforced for production
- ✅ Cleartext traffic permitted for development

### Build Configuration
- **Debug APK:** ~40-50 MB
- **Release APK:** ~20-25 MB
- **ProGuard:** Enabled in release
- **MultiDex:** Enabled

---

## 🎯 Current Status

### ✅ Completed Features
1. Authentication system (login/logout)
2. Dashboard with stats
3. Add transaction (Uang & Beras)
4. Multiple rice types support
5. Infaq/Shadaqah field
6. Auto-calculation with breakdown
7. Transaction list & detail
8. Annual reports
9. Settings management (admin)
10. Rice types management (admin)
11. Modern Tokopedia-style UI
12. Currency formatting (Rp 10.000)
13. Android 10-16 support
14. Network security config
15. Type-safe model parsing

### 🚧 Future Enhancements
1. Receipt PDF generation
2. Export to Excel
3. Push notifications
4. Print receipt (Bluetooth printer)
5. Offline mode with sync
6. Photo muzakki (KTP scan)
7. Barcode/QR generation
8. SMS notification
9. WhatsApp integration
10. Multi-language (EN/ID)

### 🔒 Production Checklist
Before deploying to production:
1. [ ] Generate release signing key
2. [ ] Update applicationId (if needed)
3. [ ] Remove debug flags
4. [ ] Update API base URL to production
5. [ ] Test on multiple devices
6. [ ] Test on Android 10, 13, 14, 16
7. [ ] Performance testing
8. [ ] Security audit
9. [ ] User acceptance testing
10. [ ] Play Store listing ready

---

## 📚 Documentation Files

- **TESTING_GUIDE.md** - Comprehensive testing scenarios
- **ANDROID_PERMISSIONS_SETUP.md** - Detailed permissions guide
- **SPEC_ZAKAT_FITRAH.md** - Feature specifications
- **MODERN_UI_TOKOPEDIA_STYLE.md** - UI implementation details
- **API_DOCUMENTATION.md** - Backend API reference
- **QUICK_START.md** - This file

---

## 💡 Tips

### Development Workflow
1. Keep backend running in Terminal 1
2. Use `flutter run` in Terminal 2
3. Use hot reload (press `r` in terminal) for quick changes
4. Use hot restart (press `R` in terminal) if hot reload doesn't work
5. Check logs regularly: `flutter logs`

### Best Practices
- Always test on physical device (emulator may not reflect real behavior)
- Test network switching (WiFi ↔ mobile data)
- Test app restart (data persistence)
- Test background → foreground (app state)
- Test with different user roles (admin vs regular user)

### Performance
- Keep API responses fast (< 1 second)
- Use pagination for large lists
- Show loading indicators
- Cache data when appropriate
- Handle errors gracefully

---

## 🆘 Getting Help

### Check Logs First
```bash
flutter logs
```

### Common Error Patterns

**"Failed to connect"** → Backend issue
- Check backend running
- Verify WiFi connection
- Test backend URL in browser

**"Type 'String' is not a subtype"** → Model parsing issue
- Already fixed with Helpers
- Check new model classes

**"Cleartext HTTP traffic"** → Network security config issue
- Rebuild app: `flutter clean && flutter run`
- Check network_security_config.xml

**"Permission denied"** → Permission not granted
- Check AndroidManifest.xml
- Request runtime permission if needed

---

## ✨ Ready to Go!

**Start testing:**
```bash
# Terminal 1
cd d:\aplikasi_zakat\backend_laravel
php artisan serve --host=192.168.1.197 --port=8000

# Terminal 2
cd d:\aplikasi_zakat\frontend_flutter
flutter run
```

**Expected result:** App installs and runs successfully on your Android 16 device! 🎉
