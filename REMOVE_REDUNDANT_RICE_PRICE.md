# Penghapusan Field "Harga Beras Per Kg" dari Pengaturan

## Alasan Perubahan

Field **"Harga Beras Per Kg"** di menu Pengaturan Zakat sudah **tidak relevan** karena sistem sekarang sudah memiliki fitur **Kelola Jenis Beras** yang lebih lengkap.

### Sebelum (Redundan)
- ❌ Pengaturan Zakat → Harga Beras Per Kg (single price)
- ✅ Kelola Jenis Beras → Multiple rice types dengan harga berbeda

### Sesudah (Clean)
- ✅ Pengaturan Zakat → Hanya Zakat Fitrah per Jiwa (kg)
- ✅ Kelola Jenis Beras → Mengelola semua harga beras

## Perubahan yang Dilakukan

### Backend

#### 1. SettingsService (`app/Services/SettingsService.php`)
**Dihapus:**
- `rice_price_per_kg` dari response `getAllSettings()`
- Logic update `rice_price_per_kg` dari `updateSettings()`

**Tetap ada:**
- `fitrah_rice_per_person` - Jumlah beras zakat per jiwa (kg)

#### 2. UpdateSettingsRequest (`app/Http/Requests/Settings/UpdateSettingsRequest.php`)
**Dihapus:**
- Validation rules untuk `rice_price_per_kg`
- Custom validation messages untuk `rice_price_per_kg`

**Tetap ada:**
- Validation untuk `fitrah_rice_per_person`

### Frontend

#### 3. ZakatSettings Model (`lib/models/zakat_settings.dart`)
**Dihapus:**
- Field `ricePricePerKg`
- Parameter di constructor
- Parsing dari JSON
- Method `calculateMoneyAmount()` (tidak diperlukan lagi)

**Tetap ada:**
- Field `fitrahRicePerPerson`
- Method `calculateRiceAmount()` untuk pembayaran BERAS

#### 4. ProfileScreen (`lib/screens/profile/profile_screen.dart`)
**Dihapus:**
- `_ricePriceController` TextEditingController
- Input field "Harga Beras per Kg"
- Logic untuk load dan save `ricePricePerKg`

**Tetap ada:**
- `_fitrahRiceController` untuk "Zakat Fitrah per Jiwa"
- Penjelasan bahwa harga uang menggunakan jenis beras yang dipilih

## Cara Kerja Sekarang

### Pembayaran BERAS
```
Jumlah Beras = Jumlah Jiwa × Zakat Fitrah per Jiwa (dari Pengaturan)
Contoh: 3 jiwa × 2.5 kg = 7.5 kg beras
```

### Pembayaran UANG
```
1. Muzakki pilih JENIS BERAS (Premium/Medium/Ekonomis)
2. Jumlah Uang = Jumlah Jiwa × Zakat Fitrah per Jiwa × Harga Jenis Beras
3. Bisa tambah Infaq/Shadaqah (opsional)

Contoh:
- Jenis: Premium (Rp 15.000/kg)
- Jiwa: 3 orang
- Zakat: 3 × 2.5 kg × Rp 15.000 = Rp 112.500
- Infaq: Rp 10.000
- Total: Rp 122.500
```

## Menu Pengaturan Sekarang

### Admin - Pengaturan Zakat
Hanya berisi 1 field:
- **Zakat Fitrah per Jiwa (kg)** - Default: 2.5 kg
  - Digunakan untuk kalkulasi pembayaran BERAS
  - Digunakan sebagai multiplier untuk pembayaran UANG

**Catatan:**
> *Untuk pembayaran dengan UANG, harga menggunakan jenis beras yang dipilih muzakki.*

### Admin - Kelola Jenis Beras
Mengelola berbagai jenis beras dengan harga berbeda:
- Premium - Rp 15.000/kg
- Medium - Rp 12.000/kg
- Ekonomis - Rp 10.000/kg

Setiap jenis bisa:
- Edit nama dan harga
- Toggle aktif/non-aktif
- Tidak bisa dihapus jika sudah digunakan di transaksi

## Keuntungan Perubahan

### 1. ✅ Tidak Ada Redundansi
- Satu sumber data untuk harga beras (Jenis Beras)
- Tidak ada konflik antara harga di Pengaturan vs Jenis Beras

### 2. ✅ Lebih Fleksibel
- Muzakki bisa pilih jenis beras sesuai kemampuan
- Admin bisa mengelola banyak jenis beras dengan harga berbeda

### 3. ✅ Lebih Maintainable
- Hanya perlu update harga di satu tempat (Jenis Beras)
- Tidak perlu sinkronisasi 2 field berbeda

### 4. ✅ UI Lebih Bersih
- Form Pengaturan lebih sederhana
- Tidak membingungkan admin

## Migration (Optional)

Jika ingin membersihkan data lama:

```bash
# Hapus setting 'rice_price_per_kg' dari database
php artisan tinker
```

```php
App\Models\ZakatSetting::where('key', 'rice_price_per_kg')->delete();
```

**Note:** Tidak wajib karena sistem sudah ignore field ini.

## Testing

Setelah perubahan ini, test:

✅ **Admin - Pengaturan:**
1. Hanya tampil 1 field: "Zakat Fitrah per Jiwa"
2. Simpan pengaturan berhasil
3. Nilai tersimpan dan muncul kembali saat reload

✅ **Admin - Jenis Beras:**
1. CRUD jenis beras berfungsi
2. Harga bisa diubah tanpa affect pengaturan zakat

✅ **Transaksi - Pembayaran Beras:**
1. Kalkulasi: jiwa × fitrah_rice_per_person
2. Tidak terpengaruh jenis beras

✅ **Transaksi - Pembayaran Uang:**
1. Dropdown jenis beras muncul
2. Kalkulasi: jiwa × fitrah_rice_per_person × harga jenis beras
3. Bisa tambah infaq
4. Total = zakat + infaq

## Files Modified

### Backend
- ✏️ `app/Services/SettingsService.php`
- ✏️ `app/Http/Requests/Settings/UpdateSettingsRequest.php`

### Frontend
- ✏️ `lib/models/zakat_settings.dart`
- ✏️ `lib/screens/profile/profile_screen.dart`

### Database
- ℹ️ Tabel `zakat_settings` tetap ada (tidak perlu migration)
- ℹ️ Data lama `rice_price_per_kg` akan di-ignore oleh sistem

## Status: ✅ SELESAI

Sistem sekarang lebih clean, tidak ada redundansi, dan lebih mudah di-maintain!
