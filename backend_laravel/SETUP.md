# Setup Guide - Aplikasi Zakat Backend

## Requirements
- PHP >= 8.3
- MySQL
- Composer
- Laravel 13

## Installation Steps

### 1. Install Dependencies
```bash
composer install
```

### 2. Setup Database
Buat database MySQL dengan nama `aplikasi_zakat`:
```sql
CREATE DATABASE aplikasi_zakat CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 3. Configure Environment
File `.env` sudah dikonfigurasi. Pastikan settingan berikut:
```
DB_DATABASE=aplikasi_zakat
DB_USERNAME=root
DB_PASSWORD=

APP_URL=http://192.168.1.197:8000
```

### 4. Run Migrations
```bash
php artisan migrate
```

### 5. Seed Database (Optional - untuk data testing)
```bash
php artisan db:seed
```

Ini akan membuat 3 user:
- Admin: admin@zakat.com / password123
- User: user@zakat.com / password123  
- Inactive User: inactive@zakat.com / password123 (tidak bisa login)

### 6. Start Development Server
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Server akan berjalan di: `http://192.168.1.197:8000`

### 7. Test API
Test dengan curl atau Postman:
```bash
curl http://192.168.1.197:8000/api/health
```

Response:
```json
{
    "success": true,
    "message": "API is running",
    "timestamp": "2024-01-01T00:00:00.000000Z"
}
```

## API Endpoints
Lihat file `API_DOCUMENTATION.md` untuk detail lengkap semua endpoint.

## Project Structure

```
app/
├── Http/
│   ├── Controllers/
│   │   └── Api/
│   │       └── V1/
│   │           └── AuthController.php      # Auth endpoints
│   ├── Middleware/
│   │   └── CheckUserActive.php             # Check user active status
│   ├── Requests/
│   │   └── Auth/
│   │       └── LoginRequest.php            # Login validation
│   └── Resources/
│       └── UserResource.php                # User response format
├── Models/
│   └── User.php                            # User model with Sanctum
└── Services/
    └── AuthService.php                     # Auth business logic

database/
├── migrations/
│   ├── 2024_01_01_000003_create_personal_access_tokens_table.php
│   └── 2024_01_01_000004_add_additional_fields_to_users_table.php
└── seeders/
    ├── UserSeeder.php
    └── DatabaseSeeder.php

routes/
├── api.php                                 # Main API routes
└── api/
    └── v1.php                              # API v1 routes
```

## Architecture

### Layer Structure
1. **Routes** (`routes/api/v1.php`)
   - Define endpoints dan grouping
   - Menerapkan middleware

2. **Controllers** (`app/Http/Controllers/Api/V1`)
   - Thin controllers
   - Handle HTTP request/response
   - Delegate ke service layer

3. **Requests** (`app/Http/Requests`)
   - Validation logic
   - Custom error messages

4. **Services** (`app/Services`)
   - Business logic
   - Database transactions
   - Complex operations

5. **Resources** (`app/Http/Resources`)
   - Format API responses
   - Transform model data

6. **Models** (`app/Models`)
   - Database interaction
   - Relationships
   - Accessors/Mutators

### Benefits
- ✅ **Separation of Concerns**: Setiap layer punya tanggung jawab jelas
- ✅ **Testable**: Mudah untuk unit testing
- ✅ **Maintainable**: Mudah untuk maintenance dan update
- ✅ **Scalable**: Mudah untuk menambah fitur baru
- ✅ **Reusable**: Service bisa dipakai di berbagai controller

## Security Features

1. **Laravel Sanctum**: Token-based authentication untuk API
2. **Password Hashing**: Bcrypt hashing untuk password
3. **Active User Check**: Middleware untuk cek user aktif
4. **Token Management**: Support multiple devices dengan token management
5. **Input Validation**: Request validation untuk semua input
6. **SQL Injection Protection**: Eloquent ORM dengan prepared statements

## API Versioning

API menggunakan versioning untuk backward compatibility:
- `/api/v1/*` - Version 1 (current)
- Future: `/api/v2/*` - Version 2

## Testing dari Flutter

Untuk koneksi dari HP ke laptop via WiFi yang sama:

1. Pastikan firewall Windows mengizinkan port 8000
2. Jalankan server dengan: `php artisan serve --host=0.0.0.0 --port=8000`
3. Gunakan base URL: `http://192.168.1.197:8000/api`
4. Test dengan:
   ```dart
   final response = await http.get(
     Uri.parse('http://192.168.1.197:8000/api/health'),
   );
   ```

## Common Commands

```bash
# Clear cache
php artisan config:clear
php artisan cache:clear
php artisan route:clear

# View routes
php artisan route:list

# Run migrations
php artisan migrate

# Rollback migrations
php artisan migrate:rollback

# Seed database
php artisan db:seed

# Fresh migration with seed
php artisan migrate:fresh --seed
```

## Troubleshooting

### Cannot connect from mobile
1. Check firewall settings
2. Make sure both devices in same WiFi
3. Verify IP address with `ipconfig`
4. Test from browser: `http://192.168.1.197:8000/api/health`

### Token authentication failed
1. Check if token is included in header: `Authorization: Bearer {token}`
2. Verify token is not expired
3. Check if user is active

### Database connection error
1. Verify MySQL is running
2. Check database credentials in `.env`
3. Ensure database exists

## Next Steps

Untuk menambah fitur baru:

1. Buat migration untuk table baru
2. Buat model dengan relationships
3. Buat service untuk business logic
4. Buat request untuk validation
5. Buat resource untuk response format
6. Buat controller (thin)
7. Tambahkan routes di `routes/api/v1.php`
8. Update dokumentasi di `API_DOCUMENTATION.md`
