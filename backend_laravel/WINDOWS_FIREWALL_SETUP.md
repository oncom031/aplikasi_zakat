# Windows Firewall Setup untuk Laravel Server

Agar server Laravel dapat diakses dari HP melalui WiFi yang sama, Anda perlu mengizinkan port 8000 di Windows Firewall.

## Method 1: Menggunakan PowerShell (Administrator)

Buka PowerShell sebagai Administrator dan jalankan:

```powershell
# Allow inbound connection on port 8000
New-NetFirewallRule -DisplayName "Laravel Development Server" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow

# Allow outbound connection on port 8000 (optional)
New-NetFirewallRule -DisplayName "Laravel Development Server Out" -Direction Outbound -LocalPort 8000 -Protocol TCP -Action Allow
```

## Method 2: Menggunakan GUI

### 1. Buka Windows Defender Firewall
- Tekan `Win + R`
- Ketik `wf.msc`
- Tekan Enter

### 2. Buat Inbound Rule Baru
1. Klik **Inbound Rules** di sidebar kiri
2. Klik **New Rule...** di sidebar kanan
3. Pilih **Port** → Next
4. Pilih **TCP**
5. Masukkan **Specific local ports**: `8000`
6. Klik Next
7. Pilih **Allow the connection**
8. Klik Next
9. Centang semua (Domain, Private, Public)
10. Klik Next
11. Name: `Laravel Development Server`
12. Klik Finish

### 3. Buat Outbound Rule (Optional)
Ulangi langkah di atas tapi pilih **Outbound Rules**

## Method 3: Menggunakan Command Prompt (Administrator)

```cmd
netsh advfirewall firewall add rule name="Laravel Dev Server" dir=in action=allow protocol=TCP localport=8000
```

## Verifikasi

### 1. Check Firewall Rule
```powershell
Get-NetFirewallRule -DisplayName "Laravel Development Server"
```

### 2. Test dari Laptop (localhost)
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:8000/api/health" -Method Get
```

### 3. Test dari Laptop (IP local)
```powershell
Invoke-RestMethod -Uri "http://192.168.1.197:8000/api/health" -Method Get
```

### 4. Test dari HP
Buka browser di HP dan akses:
```
http://192.168.1.197:8000/api/health
```

## Troubleshooting

### Still Cannot Connect?

#### 1. Check Firewall Status
```powershell
Get-NetFirewallProfile | Select-Object Name, Enabled
```

#### 2. Temporarily Disable Firewall (untuk testing)
**⚠️ WARNING: Only for testing, jangan lupa aktifkan lagi!**

```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled False
```

Untuk mengaktifkan kembali:
```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
```

#### 3. Check Port is Listening
```powershell
netstat -ano | findstr :8000
```

Harus ada output yang menunjukkan port 8000 LISTENING

#### 4. Check Network Profile
```powershell
Get-NetConnectionProfile
```

Pastikan NetworkCategory adalah "Private" bukan "Public". Jika Public, ubah ke Private:

```powershell
Set-NetConnectionProfile -InterfaceAlias "Wi-Fi" -NetworkCategory Private
```

(Ganti "Wi-Fi" dengan nama interface Anda)

#### 5. Check IP Address
```powershell
ipconfig
```

Cari "Wireless LAN adapter Wi-Fi" dan catat IPv4 Address.
Pastikan IP ini yang digunakan di Flutter dan di APP_URL.

## Start Server dengan Firewall

Setelah firewall dikonfigurasi, start server:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Output:
```
INFO  Server running on [http://0.0.0.0:8000].  

Press Ctrl+C to stop the server
```

## Alternative: Menggunakan Port Lain

Jika port 8000 bermasalah, gunakan port lain:

```bash
php artisan serve --host=0.0.0.0 --port=8080
```

Jangan lupa update:
1. Firewall rule (port 8080)
2. `.env` → `APP_URL=http://192.168.1.197:8080`
3. Flutter base URL

## Security Notes

### Untuk Development
- ✅ Allow port 8000 hanya untuk Private/Domain network
- ✅ Gunakan IP local (192.168.x.x)
- ✅ Jangan expose ke internet

### Untuk Production
- 🔒 Gunakan HTTPS (443)
- 🔒 Gunakan proper web server (Nginx/Apache)
- 🔒 Restrict IP addresses jika perlu
- 🔒 Gunakan VPN untuk remote access

## Remove Firewall Rule (jika tidak diperlukan lagi)

### PowerShell
```powershell
Remove-NetFirewallRule -DisplayName "Laravel Development Server"
```

### Command Prompt
```cmd
netsh advfirewall firewall delete rule name="Laravel Dev Server"
```

## Quick Test Script

Simpan sebagai `test_connection.ps1`:

```powershell
# Test Connection Script
$ip = "192.168.1.197"
$port = 8000
$url = "http://${ip}:${port}/api/health"

Write-Host "Testing connection to: $url" -ForegroundColor Yellow

# Test TCP connection
Write-Host "`nTesting TCP connection..." -ForegroundColor Cyan
$tcpClient = New-Object System.Net.Sockets.TcpClient
try {
    $tcpClient.Connect($ip, $port)
    Write-Host "✓ TCP connection successful" -ForegroundColor Green
    $tcpClient.Close()
} catch {
    Write-Host "✗ TCP connection failed: $_" -ForegroundColor Red
    Write-Host "`nPossible issues:" -ForegroundColor Yellow
    Write-Host "1. Server not running (run: php artisan serve --host=0.0.0.0)" -ForegroundColor White
    Write-Host "2. Firewall blocking port $port" -ForegroundColor White
    Write-Host "3. Wrong IP address" -ForegroundColor White
    exit
}

# Test HTTP request
Write-Host "`nTesting HTTP request..." -ForegroundColor Cyan
try {
    $response = Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 5
    Write-Host "✓ HTTP request successful" -ForegroundColor Green
    Write-Host "Response: $($response | ConvertTo-Json)" -ForegroundColor White
} catch {
    Write-Host "✗ HTTP request failed: $_" -ForegroundColor Red
}

Write-Host "`nCheck complete!" -ForegroundColor Green
```

Run dengan: `.\test_connection.ps1`
