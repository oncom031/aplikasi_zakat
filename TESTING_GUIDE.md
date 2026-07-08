# Testing Guide - Aplikasi Zakat
## Android 10 - Android 16 (API 29-36)

## Overview
Panduan lengkap untuk testing aplikasi Zakat pada berbagai versi Android dengan fokus pada permissions, network, dan functionality.

---

## 🎯 Pre-Testing Checklist

### 1. Device/Emulator Information
**Your Connected Device:**
- Device: 23122PCD1G
- Android Version: **Android 16 (API 36)**
- Status: ✅ Connected and Ready

### 2. Backend Laravel Status
Pastikan backend Laravel sudah running:
```bash
cd d:\aplikasi_zakat\backend_laravel
php artisan serve --host=192.168.1.197 --port=8000
```

**Test URL:** http://192.168.1.197:8000/api/v1/auth/login

### 3. Flutter Environment
```bash
cd d:\aplikasi_zakat\frontend_flutter
flutter clean
flutter pub get
```

---

## 📱 Testing Scenarios

### Scenario 1: Fresh Install on Android 16 (Your Device)

#### Step 1.1: Build & Install
```bash
cd d:\aplikasi_zakat\frontend_flutter
flutter build apk --debug
flutter install
```

**Or run directly:**
```bash
flutter run
```

#### Step 1.2: First Launch
- [ ] App launches without crash
- [ ] Splash screen appears
- [ ] No permission dialogs on first launch (normal permissions auto-granted)
- [ ] Redirects to login screen after splash

#### Step 1.3: Network Test (Critical for Android 10+)
- [ ] Login screen loads properly
- [ ] Test account cards visible
- [ ] Click "Admin Account" card
  - Email: admin@zakat.com
  - Password: password123
- [ ] API call to 192.168.1.197:8000 succeeds
- [ ] Token received and stored
- [ ] Redirects to main screen

**Expected Behavior:**
✅ HTTP cleartext allowed for 192.168.1.197
✅ No "Cleartext HTTP traffic not permitted" error
✅ Successful login

**If Failed:**
- Check `network_security_config.xml` includes 192.168.1.197
- Verify `android:usesCleartextTraffic="true"` in manifest
- Check backend is running on 192.168.1.197:8000

#### Step 1.4: Dashboard & Navigation
- [ ] Dashboard loads with stats
- [ ] Bottom navigation works (4 tabs)
- [ ] All API calls succeed
- [ ] No network errors in console

#### Step 1.5: Add Transaction
- [ ] Navigate to "Tambah" tab
- [ ] Form fields load correctly
- [ ] Payment type selector works (Uang/Beras)
- [ ] Rice type dropdown appears (when Uang selected)
- [ ] Rice types load from API
- [ ] Auto-calculation works:
  - Zakat = (jiwa × fitrah_per_person × rice_price)
  - Total = Zakat + Infaq
- [ ] Infaq field has currency formatting
- [ ] Submit button works
- [ ] Transaction saved successfully
- [ ] Redirects to transaction list

#### Step 1.6: Transaction List & Detail
- [ ] Transaction list loads
- [ ] Pagination works (if > 10 items)
- [ ] Click transaction to view detail
- [ ] Detail screen shows all information
- [ ] Back button works

#### Step 1.7: Report Screen
- [ ] Report tab loads
- [ ] Year selector works
- [ ] Data loads for selected year
- [ ] Summary cards display correctly
- [ ] Scroll works (no overflow)

#### Step 1.8: Profile & Settings (Admin Only)
- [ ] Profile tab loads
- [ ] Admin sees "Kelola Jenis Beras" menu
- [ ] Settings load (fitrah per person)
- [ ] Update settings works
- [ ] Logout works

---

### Scenario 2: Permission Testing (Future Features)

#### 2.1: Storage Permission (Android 10-12)
**When implementing receipt export/download:**

```dart
// For Android 10-12 (API 29-32)
if (Platform.isAndroid && androidVersion <= 32) {
  var status = await Permission.storage.request();
  if (status.isGranted) {
    // Save file
  }
}
```

**Testing:**
- [ ] Permission dialog appears
- [ ] "Allow" grants permission
- [ ] "Deny" shows error message
- [ ] File saved to correct location

#### 2.2: Media Permission (Android 13+)
**When implementing image/media features:**

```dart
// For Android 13+ (API 33+)
if (Platform.isAndroid && androidVersion >= 33) {
  var status = await Permission.photos.request();
  if (status.isGranted) {
    // Access photos
  }
}
```

**Testing:**
- [ ] Permission dialog appears
- [ ] Granular options work (selected photos only)
- [ ] Permission persists across app restarts

---

### Scenario 3: Network Switching

#### 3.1: WiFi to Mobile Data
- [ ] Login on WiFi (192.168.1.197:8000)
- [ ] Switch to mobile data
- [ ] App shows connection error (expected - local IP not reachable)
- [ ] Switch back to WiFi
- [ ] App reconnects automatically

#### 3.2: Offline Mode
- [ ] Turn off all network
- [ ] App shows appropriate error messages
- [ ] No app crashes
- [ ] Turn on network
- [ ] App recovers

---

### Scenario 4: Android Version-Specific Testing

#### Android 10 (API 29) - If Available
**Key Features to Test:**
- [ ] Scoped storage works
- [ ] Dark theme toggle (if implemented)
- [ ] Gesture navigation compatible
- [ ] No legacy storage warnings

#### Android 11 (API 30) - If Available
**Key Features to Test:**
- [ ] One-time permissions work (future feature)
- [ ] Auto-reset permissions (leave app unused for 3 months)
- [ ] No package visibility issues

#### Android 12 (API 31-32) - If Available
**Key Features to Test:**
- [ ] Splash screen API compatible
- [ ] Material You colors work
- [ ] Approximate location (future feature)

#### Android 13 (API 33) - If Available
**Key Features to Test:**
- [ ] Notification permission granted (future push notifications)
- [ ] Granular media permissions work
- [ ] Themed app icons (if implemented)

#### Android 14-15 (API 34-35) - If Available
**Key Features to Test:**
- [ ] Predictive back gesture works
- [ ] Edge-to-edge display correct
- [ ] Health Connect compatible (future feature)

#### Android 16 (API 36) - Your Current Device ✅
**Key Features to Test:**
- [ ] Latest security requirements met
- [ ] No deprecated API usage warnings
- [ ] Credential manager compatible (future feature)

---

## 🔧 Debug Commands

### Check Logs
```bash
flutter logs
```

### Check Device Info
```bash
flutter devices
adb devices
adb shell getprop ro.build.version.sdk
```

### Network Debugging
```bash
# Check if backend reachable from device
adb shell ping 192.168.1.197

# Check HTTP request
adb shell am start -a android.intent.action.VIEW -d http://192.168.1.197:8000
```

### Permission Debugging
```bash
# List all app permissions
adb shell dumpsys package com.example.aplikasi_zakat | findstr permission

# Grant permission manually (for testing)
adb shell pm grant com.example.aplikasi_zakat android.permission.INTERNET

# Revoke permission
adb shell pm revoke com.example.aplikasi_zakat android.permission.READ_EXTERNAL_STORAGE
```

---

## 🐛 Common Issues & Solutions

### Issue 1: "Cleartext HTTP traffic not permitted"
**Symptoms:**
- API calls fail with "Cleartext" error
- Login doesn't work
- Dashboard shows empty data

**Solution:**
1. Verify `network_security_config.xml`:
```xml
<domain includeSubdomains="true">192.168.1.197</domain>
```

2. Check AndroidManifest.xml:
```xml
android:usesCleartextTraffic="true"
android:networkSecurityConfig="@xml/network_security_config"
```

3. Rebuild app:
```bash
flutter clean
flutter pub get
flutter build apk --debug
flutter install
```

### Issue 2: App crashes on launch
**Symptoms:**
- App closes immediately after splash
- White screen then crash
- Error in logs

**Debug:**
```bash
flutter logs | findstr "FATAL"
adb logcat | findstr "AndroidRuntime"
```

**Common Causes:**
- Missing dependency
- Null safety issue
- Permission not in manifest
- ProGuard too aggressive (release build)

**Solution:**
1. Check logs for specific error
2. Verify all dependencies installed: `flutter pub get`
3. Check model parsing (type casting)
4. Disable ProGuard temporarily: `isMinifyEnabled = false`

### Issue 3: Backend not reachable
**Symptoms:**
- Connection timeout
- "Failed to connect" error
- API calls fail

**Debug:**
```bash
# From device shell
adb shell ping 192.168.1.197

# Test backend URL
curl http://192.168.1.197:8000/api/v1/auth/login
```

**Solution:**
1. Ensure device and PC on same WiFi network
2. Check Windows Firewall allows connections on port 8000
3. Verify backend running: `php artisan serve --host=192.168.1.197 --port=8000`
4. Test from browser on PC: http://192.168.1.197:8000

### Issue 4: Type casting errors
**Symptoms:**
- Error: "type 'String' is not a subtype of type 'num'"
- Models parsing fails
- Data not displaying

**Solution:**
Already fixed with `Helpers` utility class. If still occurs:
1. Check new model classes use `Helpers.toDouble()`, `Helpers.toInt()`
2. Verify backend returns correct types
3. Test API response in Postman

### Issue 5: Storage permission denied (Future)
**Symptoms:**
- File save fails
- Receipt export doesn't work

**Solution:**
1. Check permission in AndroidManifest.xml
2. Request runtime permission:
```dart
await Permission.storage.request();
```
3. For Android 13+, use granular permissions:
```dart
await Permission.photos.request();
```

---

## 📊 Performance Testing

### APK Size Check
```bash
flutter build apk --release
```
**Expected Size:**
- Debug APK: ~40-50 MB ✅
- Release APK: ~20-25 MB ✅
- Release APK (split): ~15-18 MB per ABI ✅

### Build Time
**Expected:**
- First build: 2-5 minutes
- Incremental build: 10-30 seconds
- Hot reload: 1-3 seconds

### Memory Usage
**Expected:**
- Idle: 80-120 MB
- Active use: 120-200 MB
- Peak (loading data): 200-300 MB

### Battery Impact
**Expected:**
- Low (mostly idle): < 1% per hour
- Active use: 2-5% per hour
- Should not drain battery excessively

---

## ✅ Sign-Off Checklist

### Core Functionality
- [ ] Login/Logout works
- [ ] Dashboard loads correctly
- [ ] Add transaction works (both Uang & Beras)
- [ ] Transaction list & detail work
- [ ] Reports load correctly
- [ ] Settings update works (admin)
- [ ] Rice types management works (admin)

### Network & Permissions
- [ ] HTTP cleartext allowed for local dev
- [ ] HTTPS works for production (future)
- [ ] INTERNET permission granted automatically
- [ ] No unexpected permission dialogs

### Android Compatibility
- [ ] Works on Android 10 (API 29) - if tested
- [ ] Works on Android 11 (API 30) - if tested
- [ ] Works on Android 12 (API 31-32) - if tested
- [ ] Works on Android 13 (API 33) - if tested
- [ ] Works on Android 14 (API 34) - if tested
- [ ] Works on Android 15 (API 35) - if tested
- [ ] **Works on Android 16 (API 36)** - Your device ✅

### UI/UX
- [ ] Tokopedia-style summary card displays correctly
- [ ] Currency formatting works (Rp 10.000)
- [ ] Auto-calculation updates in real-time
- [ ] Forms validate properly
- [ ] Error messages clear and helpful
- [ ] Loading states visible
- [ ] Navigation smooth

### Stability
- [ ] No crashes during normal use
- [ ] No memory leaks
- [ ] Handles network errors gracefully
- [ ] Recovers from background/foreground
- [ ] Works after app restart

---

## 📝 Test Results Template

### Device Information
- **Device:** 23122PCD1G
- **Android Version:** 16 (API 36)
- **Tested Date:** _______________
- **Tester:** _______________

### Test Results

| Test Case | Status | Notes |
|-----------|--------|-------|
| Fresh install | ⬜ Pass / ⬜ Fail | |
| Login functionality | ⬜ Pass / ⬜ Fail | |
| Network API calls | ⬜ Pass / ⬜ Fail | |
| Dashboard loading | ⬜ Pass / ⬜ Fail | |
| Add transaction (Uang) | ⬜ Pass / ⬜ Fail | |
| Add transaction (Beras) | ⬜ Pass / ⬜ Fail | |
| Auto-calculation | ⬜ Pass / ⬜ Fail | |
| Infaq field formatting | ⬜ Pass / ⬜ Fail | |
| Transaction list | ⬜ Pass / ⬜ Fail | |
| Transaction detail | ⬜ Pass / ⬜ Fail | |
| Reports | ⬜ Pass / ⬜ Fail | |
| Settings (admin) | ⬜ Pass / ⬜ Fail | |
| Rice types (admin) | ⬜ Pass / ⬜ Fail | |
| Logout | ⬜ Pass / ⬜ Fail | |

### Issues Found
1. 
2. 
3. 

### Overall Status
⬜ **READY FOR PRODUCTION**
⬜ **NEEDS FIXES**
⬜ **MAJOR ISSUES**

---

## 🚀 Quick Start Testing (5 Minutes)

**Fastest way to verify app works:**

```bash
# Terminal 1: Start backend
cd d:\aplikasi_zakat\backend_laravel
php artisan serve --host=192.168.1.197 --port=8000

# Terminal 2: Run app
cd d:\aplikasi_zakat\frontend_flutter
flutter run
```

**On device:**
1. Wait for app to install and launch
2. Click "Admin Account" test card on login screen
3. Verify dashboard loads with data
4. Navigate to "Tambah" tab
5. Fill form and add transaction
6. Verify transaction appears in list
7. Check reports tab loads
8. ✅ If all above work → **App is functional!**

---

## 📚 Related Documentation

- [ANDROID_PERMISSIONS_SETUP.md](./ANDROID_PERMISSIONS_SETUP.md) - Complete permissions guide
- [SPEC_ZAKAT_FITRAH.md](./SPEC_ZAKAT_FITRAH.md) - Feature specifications
- [API_DOCUMENTATION.md](./backend_laravel/API_DOCUMENTATION.md) - API endpoints
- [MODERN_UI_TOKOPEDIA_STYLE.md](./MODERN_UI_TOKOPEDIA_STYLE.md) - UI implementation

---

## 🎉 Success Criteria

**App is ready for production when:**
1. ✅ All core features work on Android 16 (your device)
2. ✅ No crashes during normal usage
3. ✅ Network calls succeed (HTTP cleartext works)
4. ✅ UI responsive and modern
5. ✅ Forms validate correctly
6. ✅ Data persists across app restarts
7. ✅ Admin features work (rice types, settings)
8. ✅ No permission errors

**Current Status:** 🟡 Ready for Testing

**Next Step:** Run `flutter run` and test on your Android 16 device!
