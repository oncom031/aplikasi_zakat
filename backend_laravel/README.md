# Aplikasi Zakat - Backend Laravel API

Backend API untuk aplikasi zakat menggunakan Laravel 13 dengan autentikasi Sanctum untuk mobile app Flutter.

## 🚀 Quick Start

### 1. Install Dependencies
```bash
composer install
```

### 2. Setup Database
Buat database MySQL:
```sql
CREATE DATABASE aplikasi_zakat CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 3. Run Migrations & Seed
```bash
php artisan migrate:fresh --seed
```

### 4. Start Server
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Server akan berjalan di: **http://192.168.1.197:8000**

---

## 📱 Akses dari HP/Flutter

Pastikan HP dan laptop terhubung ke **WiFi yang sama**.

Base URL untuk Flutter: `http://192.168.1.197:8000/api`

Test koneksi dari browser HP:
```
http://192.168.1.197:8000/api/health
```

---

## 👤 Default Users

Setelah seeding, tersedia akun testing:

| Role | Email | Password | Status |
|------|-------|----------|--------|
| Admin | admin@zakat.com | password123 | Active |
| User | user@zakat.com | password123 | Active |
| Inactive | inactive@zakat.com | password123 | Inactive |

---

## 📚 Dokumentasi

- **[SETUP.md](SETUP.md)** - Panduan instalasi lengkap dan arsitektur
- **[API_DOCUMENTATION.md](API_DOCUMENTATION.md)** - Detail semua API endpoints
- **[API_TEST.md](API_TEST.md)** - Cara testing dengan cURL/Postman/PowerShell
- **[FLUTTER_INTEGRATION.md](FLUTTER_INTEGRATION.md)** - Panduan integrasi dengan Flutter

---

## 🏗️ Arsitektur

Struktur modular dan scalable dengan separation of concerns:

```
app/
├── Http/
│   ├── Controllers/Api/V1/  # Thin controllers
│   ├── Middleware/           # Custom middleware
│   ├── Requests/Auth/        # Validation logic
│   └── Resources/            # Response formatting
├── Models/                   # Database models
├── Services/                 # Business logic
└── Exceptions/               # Custom exception handler

routes/
├── api.php                   # Main routes
└── api/v1.php               # API v1 routes (versioning)
```

### Layer Responsibilities:
1. **Routes** - Define endpoints & middleware
2. **Controllers** - Handle HTTP, delegate to services
3. **Requests** - Input validation
4. **Services** - Business logic & transactions
5. **Resources** - Format API responses
6. **Models** - Database interaction

---

## 🔐 Security Features

- ✅ Laravel Sanctum token authentication
- ✅ Password hashing (Bcrypt)
- ✅ Active user middleware
- ✅ Multiple device token management
- ✅ Input validation
- ✅ SQL injection protection (Eloquent ORM)
- ✅ API exception handling

---

## 🛣️ API Endpoints

### Public
```
GET  /api/health              # Health check
POST /api/v1/auth/login       # Login
```

### Protected (requires Bearer token)
```
POST /api/v1/auth/logout         # Logout current device
POST /api/v1/auth/logout-all     # Logout all devices
GET  /api/v1/auth/profile        # Get user profile
POST /api/v1/auth/refresh-token  # Refresh token
```

Lihat detail lengkap di [API_DOCUMENTATION.md](API_DOCUMENTATION.md)

---

## 🧪 Testing

### Quick Test dengan PowerShell:
```powershell
# Health check
Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/health" -Method Get

# Login
$body = @{
    email = "admin@zakat.com"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-RestMethod `
    -Uri "http://192.168.1.197:8000/api/v1/auth/login" `
    -Method Post `
    -ContentType "application/json" `
    -Body $body

$token = $response.data.token
Write-Host "Token: $token"
```

Lihat lebih banyak test di [API_TEST.md](API_TEST.md)

---

## 🔄 API Versioning

API menggunakan versioning untuk backward compatibility:
- `/api/v1/*` - Version 1 (current)
- `/api/v2/*` - Version 2 (future)

---

## 🛠️ Common Commands

```bash
# Clear all cache
php artisan optimize:clear

# View all routes
php artisan route:list

# Fresh migration with seeding
php artisan migrate:fresh --seed

# Check Laravel version
php artisan --version
```

---

## 🔧 Configuration

### Database (.env)
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=aplikasi_zakat
DB_USERNAME=root
DB_PASSWORD=
```

### App URL (.env)
```env
APP_URL=http://192.168.1.197:8000
```

---

## 📦 Dependencies

- **Laravel 13** - PHP Framework
- **Laravel Sanctum** - API Authentication
- **MySQL** - Database

---

## 🚦 Next Steps

Untuk menambah fitur baru (contoh: Zakat Management):

1. Buat migration untuk table `zakats`
2. Buat model `Zakat` dengan relationships
3. Buat service `ZakatService` untuk business logic
4. Buat request `CreateZakatRequest` untuk validation
5. Buat resource `ZakatResource` untuk response
6. Buat controller `ZakatController` (thin)
7. Tambahkan routes di `routes/api/v1.php`
8. Update dokumentasi

---

## 🐛 Troubleshooting

### Cannot connect from mobile
1. Pastikan server berjalan: `php artisan serve --host=0.0.0.0`
2. Cek firewall Windows port 8000
3. Pastikan WiFi sama antara laptop & HP
4. Verify IP: `ipconfig`

### Token authentication failed
1. Pastikan header: `Authorization: Bearer {token}`
2. Check token belum expired (jika ada expiration)
3. Pastikan user aktif

### Database connection error
1. Verify MySQL running
2. Check credentials di `.env`
3. Pastikan database exists

---

## 📝 License

This project is open-sourced software licensed under the MIT license.

---

## 👨‍💻 Development

Struktur ini dibuat dengan best practices:
- **Modular** - Easy to maintain
- **Scalable** - Easy to extend
- **Testable** - Easy to test
- **Secure** - Built-in security features
- **Documented** - Comprehensive documentation

Happy coding! 🚀
