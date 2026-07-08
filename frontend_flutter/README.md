# Aplikasi Zakat - Flutter Frontend

Frontend mobile aplikasi zakat menggunakan Flutter yang terhubung dengan Laravel backend.

## 🚀 Cara Menjalankan

### 1. Pastikan Backend Sudah Running

Buka terminal di folder `backend_laravel` dan jalankan:
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Atau double-click file `START_SERVER.bat`

### 2. Pastikan HP dan Laptop di WiFi yang Sama

- Laptop: 192.168.1.197
- HP: Harus terhubung ke WiFi yang sama

### 3. Update IP (Jika Berbeda)

#### Option A: Quick (Edit .env file)
Edit file `.env.development`:
```env
API_BASE_URL=http://IP_LAPTOP_ANDA:8000/api
```

#### Option B: Gunakan Batch File
- Development (WiFi): `run_dev.bat`
- Local (localhost): `run_local.bat`

**Detail lengkap:** Lihat `ENVIRONMENT_SETUP.md`

### 4. Jalankan Flutter App

#### Menggunakan Android Device (Physical):
1. Hubungkan HP ke laptop via USB
2. Enable USB Debugging di HP
3. Jalankan:
```bash
flutter run
```

#### Menggunakan Emulator:
```bash
flutter emulators
flutter emulators --launch <emulator_id>
flutter run
```

#### Menggunakan Chrome (Web):
```bash
flutter run -d chrome
```

## 📱 Test Accounts

| Email | Password | Role |
|-------|----------|------|
| admin@zakat.com | password123 | admin |
| user@zakat.com | password123 | user |

## 📂 Struktur Project

```
lib/
├── config/
│   └── api_config.dart         # Konfigurasi API (base URL, endpoints)
├── services/
│   ├── api_service.dart        # HTTP client & token management
│   └── auth_service.dart       # Authentication logic
├── screens/
│   ├── splash_screen.dart      # Splash & auto-login check
│   ├── login_screen.dart       # Login screen
│   └── home_screen.dart        # Home screen with profile
└── main.dart                   # App entry point
```

## ✨ Features

### ✅ Sudah Selesai:
- Login dengan email & password
- Auto-login check (dari token tersimpan)
- Logout (hapus token)
- View profile
- Refresh profile
- Token management dengan SharedPreferences
- Error handling
- Loading indicators
- Beautiful UI dengan Material Design 3

### 🔜 Coming Soon:
- Hitung zakat (fitrah, maal, profesi)
- Bayar zakat
- Riwayat transaksi
- Pengaturan profile
- Push notifications

## 🔧 Troubleshooting

### Tidak Bisa Connect ke Backend

1. **Cek Backend Running:**
   ```bash
   curl http://192.168.1.197:8000/api/health
   ```

2. **Cek IP Address:**
   ```bash
   ipconfig
   ```
   Update `api_config.dart` dengan IP yang benar

3. **Cek Firewall:**
   Pastikan port 8000 allowed di Windows Firewall

4. **Cek WiFi:**
   Pastikan HP dan laptop di WiFi yang sama

### Build Error

```bash
# Clean dan rebuild
flutter clean
flutter pub get
flutter run
```

### Token Invalid

Login ulang dari aplikasi

## 📝 Development Notes

### Adding New Screen:
1. Buat file di `lib/screens/`
2. Import di file yang membutuhkan
3. Navigate menggunakan:
   ```dart
   Navigator.push(
     context,
     MaterialPageRoute(builder: (context) => NewScreen()),
   );
   ```

### Adding New API Call:
1. Tambahkan endpoint di `config/api_config.dart`
2. Buat method di `services/api_service.dart` atau buat service baru
3. Panggil dari screen

### Debugging:
```bash
# Run dengan verbose
flutter run -v

# Check logs
flutter logs

# Check devices
flutter devices
```

## 🎯 Next Steps

1. Tambah fitur hitung zakat
2. Implementasi payment gateway
3. Tambah riwayat transaksi
4. Push notifications
5. Offline mode dengan local database
6. Dark mode
