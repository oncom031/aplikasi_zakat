# Rice Types Management - Admin Feature

## 📍 Lokasi Menu

Menu pengaturan jenis beras ada di:
**Profil → Kelola Jenis Beras** (hanya muncul untuk Admin)

## ✨ Fitur

### 1. List Jenis Beras
- Tampilkan semua jenis beras (aktif & nonaktif)
- Show nama, harga, dan status
- Pull to refresh

### 2. Tambah Jenis Beras
- Klik button "Tambah Jenis Beras"
- Isi nama (misal: "Beras Super")  
- Isi harga per kg (misal: "20000")
- Validasi: harga minimal Rp 1.000
- Otomatis aktif setelah dibuat

### 3. Edit Jenis Beras
- Klik button "Edit" di card
- Ubah nama atau harga
- Update langsung

### 4. Toggle Status (Aktif/Nonaktif)
- Klik button "Aktifkan" atau "Nonaktifkan"
- Jenis beras nonaktif tidak muncul di form transaksi
- Data tetap tersimpan (tidak dihapus)

### 5. Hapus Jenis Beras
- Klik icon delete (🗑️)
- Konfirmasi hapus
- **Tidak bisa dihapus jika sudah digunakan di transaksi**
- Error message: "Jenis beras tidak dapat dihapus karena sudah digunakan di X transaksi"

## 🎯 Use Case

### Scenario 1: Tambah Jenis Beras Baru
1. Login sebagai admin
2. Buka tab **Profil**
3. Scroll ke bawah, klik **"Kelola Jenis Beras"**
4. Klik **"Tambah Jenis Beras"**
5. Isi:
   - Nama: "Beras Organik"
   - Harga: "25000"
6. Klik **"Simpan"**
7. Jenis beras baru muncul di list
8. Otomatis available di form transaksi

### Scenario 2: Edit Harga
1. Masuk menu "Kelola Jenis Beras"
2. Cari jenis beras yang mau diedit
3. Klik **"Edit"**
4. Ubah harga: 15000 → 18000
5. Klik **"Simpan"**
6. Harga terupdate
7. **Transaksi lama tetap pakai harga lama** (data historis aman)

### Scenario 3: Nonaktifkan Jenis Beras
1. Misalnya "Beras Ekonomis" mau dihentikan
2. Klik **"Nonaktifkan"**
3. Status berubah jadi "Nonaktif" (warna abu-abu)
4. **Tidak muncul lagi di form transaksi**
5. Data tetap ada (bisa diaktifkan lagi)

### Scenario 4: Hapus Jenis Beras
**Case A - Belum digunakan:**
1. Klik icon delete
2. Konfirmasi
3. Berhasil dihapus

**Case B - Sudah digunakan:**
1. Klik icon delete
2. Error: "Jenis beras tidak dapat dihapus karena sudah digunakan di 15 transaksi"
3. Solusi: Nonaktifkan saja (jangan hapus)

## 🔒 Security

- **Admin Only**: Fitur ini hanya bisa diakses admin
- Middleware `check.admin` di backend
- Button "Kelola Jenis Beras" hanya muncul jika role = admin
- Jika non-admin coba akses API → Error 403 Forbidden

## 📊 Database Impact

### Table: rice_types
- Create: Insert new row
- Update: Update nama atau harga
- Toggle: Update is_active column
- Delete: Delete row (jika belum digunakan)

### Table: zakat_transactions  
- **Tidak terpengaruh** oleh update/delete rice type
- Data historis tetap aman
- rice_type_id nullable (jika rice type dihapus, transaksi tetap ada)

## 🔄 Data Flow

```
Admin → Profile Screen
     ↓
Click "Kelola Jenis Beras"
     ↓
Rice Types Screen
     ↓
Load all rice types (GET /api/v1/rice-types/all)
     ↓
Show list dengan action buttons
```

**Actions:**
- Add → POST /api/v1/rice-types
- Edit → PUT /api/v1/rice-types/{id}
- Toggle → POST /api/v1/rice-types/{id}/toggle
- Delete → DELETE /api/v1/rice-types/{id}

## 📝 API Endpoints (Admin Only)

```
GET    /api/v1/rice-types/all          - Get all (including inactive)
POST   /api/v1/rice-types               - Create new
PUT    /api/v1/rice-types/{id}          - Update
DELETE /api/v1/rice-types/{id}          - Delete (jika belum digunakan)
POST   /api/v1/rice-types/{id}/toggle   - Toggle active status
```

## ✅ Validation

### Create/Update:
- Nama: required, max 255 chars
- Harga: required, numeric, min 1000

### Delete:
- Check jika sudah digunakan di transaksi
- Jika sudah digunakan → Error (tidak bisa dihapus)

## 💡 Tips

1. **Jangan hapus**, lebih baik nonaktifkan
2. **Update harga** tidak affect transaksi lama
3. **Sort order** diatur otomatis (newest last)
4. **Default rice types** dari seeder:
   - Beras Premium (IR64) - Rp 15.000
   - Beras Medium - Rp 12.000
   - Beras Ekonomis - Rp 10.000

## 🎨 UI Components

- **Card List**: Menampilkan setiap jenis beras
- **Status Badge**: Hijau (Aktif) / Abu-abu (Nonaktif)
- **Action Buttons**:
  - Edit (biru)
  - Aktifkan/Nonaktifkan (orange/green)
  - Delete (merah)
- **Dialog**: Add/Edit form
- **Loading Overlay**: Saat save/delete
- **SnackBar**: Success/error messages

## 🧪 Testing Checklist

- [ ] Admin bisa buka menu "Kelola Jenis Beras"
- [ ] Non-admin TIDAK lihat menu ini
- [ ] List menampilkan semua rice types
- [ ] Add new rice type berhasil
- [ ] Edit rice type berhasil
- [ ] Toggle active/inactive berhasil
- [ ] Delete (yang belum digunakan) berhasil
- [ ] Delete (yang sudah digunakan) error dengan pesan jelas
- [ ] Rice type nonaktif tidak muncul di form transaksi
- [ ] Rice type aktif muncul di form transaksi
- [ ] Pull to refresh works

## 📦 Files Changed/Created

### Backend (4 files)
- `app/Http/Controllers/Api/V1/RiceTypeController.php` - Updated (CRUD methods)
- `app/Http/Middleware/CheckAdmin.php` - Created
- `app/Models/RiceType.php` - Updated (add transactions relationship)
- `bootstrap/app.php` - Updated (register middleware)
- `routes/api/v1.php` - Updated (add admin routes)

### Frontend (5 files)
- `lib/models/rice_type.dart` - Updated (add isActive)
- `lib/services/rice_type_service.dart` - Updated (add CRUD methods)
- `lib/services/api_service.dart` - Updated (add DELETE method)
- `lib/config/api_config.dart` - Updated (add endpoints)
- `lib/screens/profile/rice_types_screen.dart` - Created (management UI)
- `lib/screens/profile/profile_screen.dart` - Updated (add button)

---

**Status**: ✅ Complete - Ready to Use
**Access**: Admin Only
**Location**: Profile → Kelola Jenis Beras
