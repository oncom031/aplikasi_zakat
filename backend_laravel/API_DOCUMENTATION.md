# API Documentation - Aplikasi Zakat

Base URL: `http://192.168.1.197:8000/api`

## Endpoints

### Health Check
```
GET /health
```
Response:
```json
{
    "success": true,
    "message": "API is running",
    "timestamp": "2024-01-01T00:00:00.000000Z"
}
```

---

## Authentication Endpoints

### 1. Login
```
POST /v1/auth/login
```

Request Body:
```json
{
    "email": "admin@zakat.com",
    "password": "password123",
    "device_name": "mobile-app" // optional
}
```

Success Response (200):
```json
{
    "success": true,
    "message": "Login berhasil",
    "data": {
        "user": {
            "id": 1,
            "name": "Administrator",
            "email": "admin@zakat.com",
            "phone": "081234567890",
            "role": "admin",
            "is_active": true,
            "email_verified_at": "2024-01-01 00:00:00",
            "created_at": "2024-01-01 00:00:00"
        },
        "token": "1|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
        "token_type": "Bearer"
    }
}
```

Error Response (401):
```json
{
    "success": false,
    "message": "Login gagal",
    "errors": {
        "email": ["Email atau password salah"]
    }
}
```

Validation Error (422):
```json
{
    "success": false,
    "message": "Validasi gagal",
    "errors": {
        "email": ["Email wajib diisi"],
        "password": ["Password minimal 8 karakter"]
    }
}
```

---

### 2. Logout
```
POST /v1/auth/logout
Authorization: Bearer {token}
```

Success Response (200):
```json
{
    "success": true,
    "message": "Logout berhasil"
}
```

---

### 3. Logout All Devices
```
POST /v1/auth/logout-all
Authorization: Bearer {token}
```

Success Response (200):
```json
{
    "success": true,
    "message": "Logout dari semua perangkat berhasil"
}
```

---

### 4. Get Profile
```
GET /v1/auth/profile
Authorization: Bearer {token}
```

Success Response (200):
```json
{
    "success": true,
    "message": "Data profil berhasil diambil",
    "data": {
        "id": 1,
        "name": "Administrator",
        "email": "admin@zakat.com",
        "phone": "081234567890",
        "role": "admin",
        "is_active": true,
        "email_verified_at": "2024-01-01 00:00:00",
        "created_at": "2024-01-01 00:00:00"
    }
}
```

---

### 5. Refresh Token
```
POST /v1/auth/refresh-token
Authorization: Bearer {token}
```

Request Body (optional):
```json
{
    "device_name": "mobile-app"
}
```

Success Response (200):
```json
{
    "success": true,
    "message": "Token berhasil diperbarui",
    "data": {
        "token": "2|yyyyyyyyyyyyyyyyyyyyyyyyyyyy",
        "token_type": "Bearer"
    }
}
```

---

## Error Responses

### Unauthenticated (401)
```json
{
    "message": "Unauthenticated."
}
```

### Account Inactive (403)
```json
{
    "success": false,
    "message": "Akun Anda tidak aktif. Silakan hubungi administrator"
}
```

### Not Found (404)
```json
{
    "message": "The route ... could not be found."
}
```

---

## Default Test Users

### Admin User
- Email: `admin@zakat.com`
- Password: `password123`
- Role: `admin`

### Regular User
- Email: `user@zakat.com`
- Password: `password123`
- Role: `user`

### Inactive User (untuk testing)
- Email: `inactive@zakat.com`
- Password: `password123`
- Status: Inactive (tidak bisa login)

---

## Headers for Protected Endpoints

```
Authorization: Bearer {your_token_here}
Content-Type: application/json
Accept: application/json
```

---

## Notes

1. **Token Authentication**: Semua endpoint yang memerlukan autentikasi harus menyertakan token di header `Authorization: Bearer {token}`

2. **Device Management**: Setiap login dengan `device_name` yang sama akan menghapus token lama untuk device tersebut

3. **Token Expiration**: Token tidak memiliki expiration time secara default. Bisa diatur di `config/sanctum.php`

4. **Active User Check**: Semua endpoint yang protected akan otomatis mengecek apakah user aktif atau tidak

5. **API Versioning**: API menggunakan versioning dengan prefix `/v1` untuk memudahkan maintenance dan backward compatibility

6. **Response Format**: Semua response mengikuti format standard:
   - `success`: boolean
   - `message`: string
   - `data`: object/array (optional)
   - `errors`: object (untuk validation errors)
