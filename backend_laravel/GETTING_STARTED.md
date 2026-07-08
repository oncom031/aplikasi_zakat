# 🚀 Getting Started - Quick Guide

## ✅ Pre-Installation Checklist

Pastikan sudah terinstall:
- [ ] PHP 8.3 atau lebih tinggi
- [ ] MySQL Server
- [ ] Composer
- [ ] Git (optional)

Check version:
```bash
php -v
mysql --version
composer --version
```

---

## 📋 Setup Steps

### Step 1: Database Setup ✅
Sudah selesai! Database sudah dibuat dengan:
- Database name: `aplikasi_zakat`
- Migrations: ✅ Sudah dijalankan
- Seeders: ✅ Sudah dijalankan

User testing tersedia:
- Admin: `admin@zakat.com` / `password123`
- User: `user@zakat.com` / `password123`

### Step 2: Dependencies ✅
Sudah selesai! Laravel Sanctum sudah terinstall.

### Step 3: Configuration ✅
Sudah selesai! File `.env` sudah dikonfigurasi dengan:
- APP_URL: `http://192.168.1.197:8000`
- Database: `aplikasi_zakat`
- Locale: Indonesian

---

## 🔥 Start Development

### 1. Configure Windows Firewall (One Time Setup)

Buka PowerShell sebagai **Administrator** dan jalankan:
```powershell
New-NetFirewallRule -DisplayName "Laravel Development Server" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
```

✅ Done! Port 8000 now accessible from other devices.

**Detail lengkap**: Lihat `WINDOWS_FIREWALL_SETUP.md`

### 2. Start Laravel Server

#### Option A: Menggunakan Batch File (Recommended)
Double-click file: `START_SERVER.bat`

#### Option B: Manual Command
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Server akan berjalan di:
- Laptop: http://localhost:8000
- HP/Flutter: http://192.168.1.197:8000

### 3. Test API

#### From Laptop (PowerShell):
```powershell
Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/health" -Method Get
```

Expected response:
```json
{
    "success": true,
    "message": "API is running",
    "timestamp": "2024-..."
}
```

#### From HP (Browser):
Buka browser dan akses:
```
http://192.168.1.197:8000/api/health
```

### 4. Test Login

```powershell
$body = @{
    email = "admin@zakat.com"
    password = "password123"
    device_name = "test"
} | ConvertTo-Json

$response = Invoke-RestMethod `
    -Uri "http://192.168.1.197:8000/api/v1/auth/login" `
    -Method Post `
    -ContentType "application/json" `
    -Body $body

$response | ConvertTo-Json -Depth 10
```

Jika berhasil, Anda akan mendapat response dengan token!

---

## 📱 Flutter Development

### 1. Setup Flutter Project
```dart
// pubspec.yaml
dependencies:
  http: ^1.2.0
  shared_preferences: ^2.2.2
```

### 2. Test Koneksi dari HP

Pastikan HP dan Laptop terhubung ke **WiFi yang sama**!

```dart
import 'package:http/http.dart' as http;

Future<void> testConnection() async {
  final response = await http.get(
    Uri.parse('http://192.168.1.197:8000/api/health'),
  );
  print(response.body);
}
```

### 3. Implement Login

Lihat complete code di: **`FLUTTER_INTEGRATION.md`**

File tersebut berisi:
- ✅ API Service class
- ✅ Auth Service class
- ✅ Login Screen example
- ✅ Token management
- ✅ Error handling

---

## 📚 Documentation Guide

Baca dokumentasi sesuai kebutuhan:

### For Backend Development:
1. **README.md** - Project overview & quick start
2. **SETUP.md** - Detailed setup & architecture
3. **PROJECT_SUMMARY.md** - Complete feature list

### For API Usage:
1. **API_DOCUMENTATION.md** - All endpoints with examples
2. **API_TEST.md** - Testing with cURL/Postman/PowerShell

### For Flutter Integration:
1. **FLUTTER_INTEGRATION.md** - Complete Flutter guide

### For Troubleshooting:
1. **WINDOWS_FIREWALL_SETUP.md** - Firewall configuration
2. **SETUP.md** (Troubleshooting section)

---

## 🎯 Development Workflow

### Daily Development:
1. Start server: Double-click `START_SERVER.bat`
2. Develop di Flutter
3. Test API endpoints
4. Stop server: Ctrl+C

### Adding New Features:
1. Create migration
2. Create model
3. Create service (business logic)
4. Create request (validation)
5. Create resource (response format)
6. Create controller (thin)
7. Add routes
8. Update documentation

**Template lengkap**: Lihat `PROJECT_SUMMARY.md` section "Next Steps"

---

## 🔧 Useful Commands

```bash
# Start server
php artisan serve --host=0.0.0.0 --port=8000

# Clear all cache
php artisan optimize:clear

# View all routes
php artisan route:list --path=api

# Fresh migration (reset database)
php artisan migrate:fresh --seed

# Check PHP version
php -v

# Check Laravel version
php artisan --version
```

---

## ⚠️ Common Issues & Solutions

### Issue: Cannot connect from HP
**Solutions:**
1. Check firewall → Run PowerShell command di Step 1
2. Check WiFi → Pastikan laptop & HP di WiFi yang sama
3. Check IP → Jalankan `ipconfig` dan verify IP masih `192.168.1.197`
4. Check server → Pastikan server running dengan `START_SERVER.bat`

### Issue: Server not starting
**Solutions:**
1. Check port 8000 sudah dipakai → Ganti ke port lain (8080)
2. Check PHP installed → Run `php -v`
3. Check MySQL running → Start MySQL service

### Issue: Token invalid
**Solutions:**
1. Re-login untuk mendapat token baru
2. Check format header: `Authorization: Bearer {token}`
3. Check user active status

### Issue: Database connection error
**Solutions:**
1. Check MySQL service running
2. Check `.env` configuration
3. Verify database `aplikasi_zakat` exists

---

## 🎉 You're Ready!

Struktur sudah lengkap dan siap untuk development:

✅ Backend API - Complete & tested  
✅ Authentication - Full featured  
✅ Documentation - Comprehensive  
✅ Flutter integration - Ready  
✅ Testing tools - Available  

**Next:**
1. Start server → `START_SERVER.bat`
2. Test API → PowerShell/Browser
3. Buat Flutter project
4. Implement login screen
5. Develop features

---

## 📞 Need Help?

1. **API Issues** → Check `API_DOCUMENTATION.md`
2. **Flutter Issues** → Check `FLUTTER_INTEGRATION.md`
3. **Server Issues** → Check `SETUP.md` Troubleshooting
4. **Firewall Issues** → Check `WINDOWS_FIREWALL_SETUP.md`

---

## 🎓 Learning Path

Untuk pemula, baca secara berurutan:
1. `README.md` - Get overview
2. `GETTING_STARTED.md` - This file
3. `API_DOCUMENTATION.md` - Understand API
4. `FLUTTER_INTEGRATION.md` - Build mobile app

Untuk advanced:
1. `SETUP.md` - Architecture deep dive
2. `PROJECT_SUMMARY.md` - Complete features
3. Source code - Study implementation

---

**Happy Coding! 🚀**

Remember:
- Server harus running untuk testing
- Laptop & HP harus di WiFi yang sama
- Firewall harus allow port 8000
- Token harus di-include di header untuk protected endpoints

**Semua sudah setup, tinggal START!** 🎯
