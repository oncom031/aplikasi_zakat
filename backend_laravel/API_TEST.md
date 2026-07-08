# API Testing Guide

Base URL: `http://192.168.1.197:8000/api`

## Test dengan cURL

### 1. Health Check
```bash
curl -X GET http://192.168.1.197:8000/api/health
```

### 2. Login (Admin)
```bash
curl -X POST http://192.168.1.197:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "{\"email\":\"admin@zakat.com\",\"password\":\"password123\",\"device_name\":\"postman\"}"
```

### 3. Login (User)
```bash
curl -X POST http://192.168.1.197:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d "{\"email\":\"user@zakat.com\",\"password\":\"password123\",\"device_name\":\"postman\"}"
```

### 4. Get Profile (gunakan token dari login)
```bash
curl -X GET http://192.168.1.197:8000/api/v1/auth/profile \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 5. Refresh Token
```bash
curl -X POST http://192.168.1.197:8000/api/v1/auth/refresh-token \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d "{\"device_name\":\"postman\"}"
```

### 6. Logout
```bash
curl -X POST http://192.168.1.197:8000/api/v1/auth/logout \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 7. Logout All Devices
```bash
curl -X POST http://192.168.1.197:8000/api/v1/auth/logout-all \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

---

## Test dengan PowerShell

### 1. Health Check
```powershell
Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/health" -Method Get
```

### 2. Login
```powershell
$body = @{
    email = "admin@zakat.com"
    password = "password123"
    device_name = "powershell"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/v1/auth/login" `
    -Method Post `
    -ContentType "application/json" `
    -Body $body

$response | ConvertTo-Json -Depth 10
$token = $response.data.token
Write-Host "Token: $token"
```

### 3. Get Profile
```powershell
$headers = @{
    "Authorization" = "Bearer $token"
    "Accept" = "application/json"
}

Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/v1/auth/profile" `
    -Method Get `
    -Headers $headers | ConvertTo-Json -Depth 10
```

### 4. Logout
```powershell
Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/v1/auth/logout" `
    -Method Post `
    -Headers $headers
```

---

## Postman Collection

### Import Settings
1. Buka Postman
2. Import > Raw text
3. Paste JSON di bawah

```json
{
  "info": {
    "name": "Aplikasi Zakat API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "variable": [
    {
      "key": "base_url",
      "value": "http://192.168.1.197:8000/api",
      "type": "string"
    },
    {
      "key": "token",
      "value": "",
      "type": "string"
    }
  ],
  "item": [
    {
      "name": "Health Check",
      "request": {
        "method": "GET",
        "header": [],
        "url": {
          "raw": "{{base_url}}/health",
          "host": ["{{base_url}}"],
          "path": ["health"]
        }
      }
    },
    {
      "name": "Login Admin",
      "event": [
        {
          "listen": "test",
          "script": {
            "exec": [
              "if (pm.response.code === 200) {",
              "    var jsonData = pm.response.json();",
              "    pm.collectionVariables.set('token', jsonData.data.token);",
              "}"
            ]
          }
        }
      ],
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          },
          {
            "key": "Accept",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n    \"email\": \"admin@zakat.com\",\n    \"password\": \"password123\",\n    \"device_name\": \"postman\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/v1/auth/login",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "login"]
        }
      }
    },
    {
      "name": "Login User",
      "event": [
        {
          "listen": "test",
          "script": {
            "exec": [
              "if (pm.response.code === 200) {",
              "    var jsonData = pm.response.json();",
              "    pm.collectionVariables.set('token', jsonData.data.token);",
              "}"
            ]
          }
        }
      ],
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          },
          {
            "key": "Accept",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n    \"email\": \"user@zakat.com\",\n    \"password\": \"password123\",\n    \"device_name\": \"postman\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/v1/auth/login",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "login"]
        }
      }
    },
    {
      "name": "Get Profile",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Accept",
            "value": "application/json"
          },
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ],
        "url": {
          "raw": "{{base_url}}/v1/auth/profile",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "profile"]
        }
      }
    },
    {
      "name": "Refresh Token",
      "event": [
        {
          "listen": "test",
          "script": {
            "exec": [
              "if (pm.response.code === 200) {",
              "    var jsonData = pm.response.json();",
              "    pm.collectionVariables.set('token', jsonData.data.token);",
              "}"
            ]
          }
        }
      ],
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          },
          {
            "key": "Accept",
            "value": "application/json"
          },
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n    \"device_name\": \"postman\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/v1/auth/refresh-token",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "refresh-token"]
        }
      }
    },
    {
      "name": "Logout",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Accept",
            "value": "application/json"
          },
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ],
        "url": {
          "raw": "{{base_url}}/v1/auth/logout",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "logout"]
        }
      }
    },
    {
      "name": "Logout All Devices",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Accept",
            "value": "application/json"
          },
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ],
        "url": {
          "raw": "{{base_url}}/v1/auth/logout-all",
          "host": ["{{base_url}}"],
          "path": ["v1", "auth", "logout-all"]
        }
      }
    }
  ]
}
```

---

## Test Scenarios

### Scenario 1: Successful Login Flow
1. Health check → Should return 200
2. Login with admin credentials → Should return token
3. Get profile with token → Should return user data
4. Logout → Should invalidate token

### Scenario 2: Invalid Credentials
1. Login with wrong password → Should return 401
2. Login with invalid email format → Should return 422

### Scenario 3: Inactive User
1. Login with inactive@zakat.com → Should return error about inactive account

### Scenario 4: Token Management
1. Login from device 1 → Get token 1
2. Login from device 2 → Get token 2
3. Both tokens should work
4. Logout all → Both tokens should be invalid

### Scenario 5: Refresh Token
1. Login → Get token
2. Use token to access profile
3. Refresh token → Get new token
4. Old token should be invalid
5. New token should work

---

## Expected Responses

### Success Login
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
        "token": "1|xxxxxxxxxxxxxxxxxxxxx",
        "token_type": "Bearer"
    }
}
```

### Failed Login
```json
{
    "success": false,
    "message": "Login gagal",
    "errors": {
        "email": ["Email atau password salah"]
    }
}
```

### Validation Error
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

### Unauthorized
```json
{
    "success": false,
    "message": "Anda belum login atau token tidak valid"
}
```

---

## Quick Test Script

Save as `test_api.ps1` untuk quick testing:

```powershell
# Test API Zakat
$baseUrl = "http://192.168.1.197:8000/api"

Write-Host "Testing API..." -ForegroundColor Green

# 1. Health Check
Write-Host "`n1. Health Check" -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method Get
    Write-Host "✓ Health check passed" -ForegroundColor Green
} catch {
    Write-Host "✗ Health check failed" -ForegroundColor Red
    exit
}

# 2. Login
Write-Host "`n2. Login Admin" -ForegroundColor Yellow
$loginBody = @{
    email = "admin@zakat.com"
    password = "password123"
    device_name = "test-script"
} | ConvertTo-Json

try {
    $login = Invoke-RestMethod -Uri "$baseUrl/v1/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $loginBody
    
    $token = $login.data.token
    Write-Host "✓ Login successful" -ForegroundColor Green
    Write-Host "  User: $($login.data.user.name)" -ForegroundColor Cyan
    Write-Host "  Role: $($login.data.user.role)" -ForegroundColor Cyan
} catch {
    Write-Host "✗ Login failed" -ForegroundColor Red
    exit
}

# 3. Get Profile
Write-Host "`n3. Get Profile" -ForegroundColor Yellow
$headers = @{
    "Authorization" = "Bearer $token"
    "Accept" = "application/json"
}

try {
    $profile = Invoke-RestMethod -Uri "$baseUrl/v1/auth/profile" `
        -Method Get `
        -Headers $headers
    
    Write-Host "✓ Profile retrieved" -ForegroundColor Green
    Write-Host "  Name: $($profile.data.name)" -ForegroundColor Cyan
    Write-Host "  Email: $($profile.data.email)" -ForegroundColor Cyan
} catch {
    Write-Host "✗ Failed to get profile" -ForegroundColor Red
}

# 4. Logout
Write-Host "`n4. Logout" -ForegroundColor Yellow
try {
    $logout = Invoke-RestMethod -Uri "$baseUrl/v1/auth/logout" `
        -Method Post `
        -Headers $headers
    
    Write-Host "✓ Logout successful" -ForegroundColor Green
} catch {
    Write-Host "✗ Logout failed" -ForegroundColor Red
}

Write-Host "`n✓ All tests completed!" -ForegroundColor Green
```

Run dengan: `.\test_api.ps1`
