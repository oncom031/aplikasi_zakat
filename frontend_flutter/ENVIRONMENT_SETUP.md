# Environment Configuration Guide

## 📋 Overview

Frontend Flutter menggunakan environment-based configuration seperti backend Laravel. Anda bisa dengan mudah switch antara:
- **Local** - Localhost (127.0.0.1)
- **Development** - WiFi/LAN (192.168.x.x)
- **Production** - Server online (https://...)

---

## 🚀 Quick Start

### Option 1: Pakai Batch File (Recommended)

**Development (WiFi Testing):**
```bash
run_dev.bat
```

**Local (Localhost):**
```bash
run_local.bat
```

**Production:**
```bash
run_prod.bat
```

**Build APK:**
```bash
build_apk.bat
```

### Option 2: Manual Command

**Development:**
```bash
copy .env.development .env
flutter run
```

**Production:**
```bash
copy .env.production .env
flutter run --release
```

---

## 📁 Environment Files

### `.env.local`
```env
API_BASE_URL=http://127.0.0.1:8000/api
```
**Untuk:** Testing di laptop dengan localhost

### `.env.development`
```env
API_BASE_URL=http://192.168.1.197:8000/api
```
**Untuk:** Testing dari HP via WiFi yang sama

### `.env.production`
```env
API_BASE_URL=https://api.zakatapp.com/api
```
**Untuk:** Deploy ke production server

### `.env.example`
Template untuk reference

---

## 🔧 Cara Ganti API URL

### 1. Edit File Environment yang Sesuai

**Untuk Development (WiFi):**
```bash
# Edit file: .env.development
API_BASE_URL=http://IP_BARU:8000/api
```

**Untuk Production:**
```bash
# Edit file: .env.production
API_BASE_URL=https://domain-baru.com/api
```

### 2. Tidak Perlu Rebuild!

Cukup restart app:
```bash
flutter run
```

---

## 📱 Step by Step: Ganti IP Backend

### Scenario 1: IP Laptop Berubah

1. **Check IP baru:**
   ```bash
   ipconfig
   ```
   Misal dapat: `192.168.1.200`

2. **Update .env.development:**
   ```env
   API_BASE_URL=http://192.168.1.200:8000/api
   ```

3. **Restart app:**
   ```bash
   run_dev.bat
   ```
   atau hot restart di Flutter (tekan `R`)

### Scenario 2: Deploy ke Server Online

1. **Update .env.production:**
   ```env
   API_BASE_URL=https://api.zakatapp.com/api
   ```

2. **Build APK:**
   ```bash
   build_apk.bat
   ```

3. **Install APK ke HP**

### Scenario 3: Testing di Multiple Environment

**Di file `lib/main.dart`, ganti:**

```dart
// Untuk local
await dotenv.load(fileName: ".env.local");

// Untuk development
await dotenv.load(fileName: ".env.development");

// Untuk production
await dotenv.load(fileName: ".env.production");
```

---

## 🎯 Comparison: Backend vs Frontend

| Task | Backend Laravel | Frontend Flutter |
|------|----------------|------------------|
| **Config File** | `.env` | `.env.development`, `.env.production` |
| **Edit URL** | `APP_URL=...` | `API_BASE_URL=...` |
| **Switch Env** | Edit `.env` | Edit `main.dart` atau pakai batch file |
| **Location** | `backend_laravel/.env` | `frontend_flutter/.env.*` |
| **After Change** | No restart needed | Restart app (hot reload) |

---

## 🔍 Debug Environment

Tambahkan ini di `lib/main.dart` untuk debug:

```dart
Future<void> main() async {
  await dotenv.load(fileName: ".env.development");
  
  // Debug: Print current config
  print('🌍 Environment: ${ApiConfig.environment}');
  print('🔗 Base URL: ${ApiConfig.baseUrl}');
  
  runApp(const MyApp());
}
```

Atau tambahkan di splash screen untuk lihat di UI:

```dart
Text('API: ${ApiConfig.baseUrl}')
```

---

## ⚙️ Advanced: Build Flavors

Untuk production-grade app, gunakan build flavors:

### 1. Setup Flavors

**android/app/build.gradle:**
```gradle
android {
    flavorDimensions "default"
    productFlavors {
        dev {
            dimension "default"
            applicationIdSuffix ".dev"
            versionNameSuffix "-dev"
        }
        prod {
            dimension "default"
        }
    }
}
```

### 2. Run dengan Flavor

```bash
# Development
flutter run --flavor dev -t lib/main_dev.dart

# Production
flutter run --flavor prod -t lib/main_prod.dart
```

### 3. Build dengan Flavor

```bash
# Development APK
flutter build apk --flavor dev -t lib/main_dev.dart

# Production APK
flutter build apk --flavor prod -t lib/main_prod.dart
```

---

## 🛡️ Security Best Practices

### 1. Jangan Commit .env Files
```bash
# .gitignore already includes:
.env
.env.local
.env.development
.env.production
```

### 2. Share .env.example
Tim bisa copy `.env.example` dan isi sesuai kebutuhan mereka

### 3. Production Secrets
Untuk production, gunakan:
- Environment variables di CI/CD
- Secret management tools
- Build-time injection

---

## 📝 Troubleshooting

### Error: "dotenv.env['API_BASE_URL'] is null"

**Solution:**
```bash
# Pastikan file .env ada
copy .env.development .env

# Atau langsung di main.dart
await dotenv.load(fileName: ".env.development");
```

### Error: "Unable to load asset: .env.development"

**Solution:**
Pastikan di `pubspec.yaml`:
```yaml
flutter:
  assets:
    - .env.development
    - .env.production
    - .env.local
```

Lalu:
```bash
flutter pub get
```

### IP Backend Berubah Terus

**Solution:** Gunakan hostname atau static IP
```env
# Daripada IP dinamis
API_BASE_URL=http://192.168.1.197:8000/api

# Lebih baik pakai hostname (di local network)
API_BASE_URL=http://mylaptop.local:8000/api

# Atau set static IP di WiFi settings
```

---

## ✅ Checklist: Deploy ke Production

- [ ] Update `.env.production` dengan URL production
- [ ] Test API production dengan Postman
- [ ] Update `main.dart` load `.env.production`
- [ ] Build APK: `build_apk.bat`
- [ ] Test APK di physical device
- [ ] Check API calls berjalan lancar
- [ ] Remove debug print statements
- [ ] Generate signed APK
- [ ] Upload ke Play Store / distribute

---

## 📞 Quick Reference

### File Locations:
```
frontend_flutter/
├── .env.example          # Template
├── .env.local            # Local development
├── .env.development      # WiFi testing
├── .env.production       # Production
├── run_dev.bat          # Run development
├── run_local.bat        # Run local
├── run_prod.bat         # Run production
├── build_apk.bat        # Build APK
└── lib/
    ├── main.dart        # Entry point (load env here)
    └── config/
        └── api_config.dart  # Read env variables
```

### Commands:
```bash
# Run development
run_dev.bat

# Build APK
build_apk.bat

# Check environment
flutter run -v | findstr "API_BASE_URL"
```

---

**Sekarang ganti environment semudah ganti file .env di backend!** 🎉
