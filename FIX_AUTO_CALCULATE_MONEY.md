# Fix: Auto Calculate Jumlah Uang (Rp) Tidak Terisi

## Problem
Saat pembayaran zakat dengan UANG, field "Jumlah Uang (Rp)" tidak otomatis terisi setelah mengisi:
- Jumlah Jiwa
- Jenis Beras (patokan harga)

## Root Cause
Setelah menghapus field `rice_price_per_kg` dari Pengaturan Zakat, backend service `ZakatTransactionService` masih mencoba mengambil harga dari settings yang sudah tidak ada:

```php
// ❌ OLD CODE - Error karena rice_price_per_kg sudah dihapus
$ricePrice = (float) ZakatSetting::getValue('rice_price_per_kg', 12000);
```

Ini menyebabkan:
1. Calculate API returns default 12000 bukan harga dari rice type yang dipilih
2. Perhitungan jadi salah
3. Field tidak terisi otomatis dengan benar

## Solution Applied

### Backend Changes (`app/Services/ZakatTransactionService.php`)

#### 1. Method `calculateSuggestedAmount()`
**Before:**
```php
if ($riceTypeId) {
    $riceType = \App\Models\RiceType::find($riceTypeId);
    $ricePrice = $riceType ? $riceType->price_per_kg : (float) ZakatSetting::getValue('rice_price_per_kg', 12000);
    $riceTypeName = $riceType ? $riceType->name : null;
} else {
    $ricePrice = (float) ZakatSetting::getValue('rice_price_per_kg', 12000);
    $riceTypeName = null;
}
```

**After:**
```php
// Get rice price from selected type or default to first active rice type
if ($riceTypeId) {
    $riceType = \App\Models\RiceType::find($riceTypeId);
} else {
    // Get first active rice type as default
    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
}

// If still no rice type found, use a reasonable default price
$ricePrice = $riceType ? $riceType->price_per_kg : 12000;
$riceTypeName = $riceType ? $riceType->name : 'Default';
```

#### 2. Method `createTransaction()`
Updated untuk tidak lagi reference ke `rice_price_per_kg` dari settings. Sekarang selalu gunakan:
1. Rice type yang dipilih user, ATAU
2. Rice type aktif pertama (berdasarkan sort_order) sebagai default

**Before:**
```php
if (isset($data['rice_type_id'])) {
    $riceType = \App\Models\RiceType::find($data['rice_type_id']);
    $ricePrice = $riceType ? $riceType->price_per_kg : (float) ZakatSetting::getValue('rice_price_per_kg', 12000);
} else {
    $ricePrice = (float) ZakatSetting::getValue('rice_price_per_kg', 12000);
}
```

**After:**
```php
if (isset($data['rice_type_id'])) {
    $riceType = \App\Models\RiceType::find($data['rice_type_id']);
} else {
    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
}
$ricePrice = $riceType ? $riceType->price_per_kg : 12000;
```

#### 3. Method `updateTransaction()`
Same fix applied untuk consistency.

## How It Works Now

### 1. User Flow - Pembayaran UANG
```
1. User pilih "Jenis Bayar" → UANG
2. Dropdown "Jenis Beras" muncul (wajib diisi)
3. User pilih jenis beras (misal: Premium - Rp 15.000/kg)
4. User isi "Jumlah Jiwa" → 3
5. ✅ AUTO: Field "Jumlah Uang (Rp)" terisi = 112.500
   - Kalkulasi: 3 jiwa × 2.5 kg × Rp 15.000 = Rp 112.500
6. (Opsional) User isi "Infaq/Shadaqah" → 10.000
7. ✅ AUTO: Field "Jumlah Uang (Rp)" update = 122.500
   - Total: Rp 112.500 + Rp 10.000 = Rp 122.500
```

### 2. Backend Calculation Logic
```php
// GET /api/v1/zakat-transactions/calculate
{
  "number_of_people": 3,
  "payment_type": "uang",
  "rice_type_id": 1  // Premium
}

// Response:
{
  "success": true,
  "data": {
    "number_of_people": 3,
    "suggested_rice": 7.5,      // 3 × 2.5 kg
    "suggested_money": 112500,  // 7.5 kg × Rp 15.000
    "rice_per_person": 2.5,
    "price_per_kg": 15000,
    "rice_type_name": "Premium"
  }
}
```

### 3. Frontend Logic
Frontend sudah benar, hanya perlu backend fix:
- Listener di `_numberOfPeopleController` → trigger `_calculateAmount()`
- Listener di `_infaqController` → trigger `_calculateAmount()` (untuk update total)
- Change jenis beras → trigger `_calculateAmount()`
- Setiap kalkulasi call API `/calculate` dengan rice_type_id

## Default Rice Type Selection

Jika user **TIDAK** memilih jenis beras (edge case):
1. Backend akan gunakan rice type **aktif pertama** (sort_order terkecil)
2. Ini memastikan selalu ada harga reference
3. Fallback hardcoded: Rp 12.000 (jika tidak ada rice type sama sekali)

## Testing Checklist

✅ **Scenario 1: Pembayaran Uang - Normal Flow**
1. Pilih "Bayar" → UANG
2. Pilih Jenis Beras → Premium (Rp 15.000)
3. Isi Jumlah Jiwa → 3
4. ✅ Field "Jumlah Uang" auto terisi: Rp 112.500
5. Isi Infaq → Rp 10.000
6. ✅ Field "Jumlah Uang" update: Rp 122.500
7. Simpan transaksi → ✅ Berhasil

✅ **Scenario 2: Ganti Jenis Beras**
1. Sudah isi Jiwa: 3, Jenis: Premium → Uang: Rp 112.500
2. Ganti Jenis Beras → Ekonomis (Rp 10.000)
3. ✅ Field "Jumlah Uang" auto update: Rp 75.000
4. (3 × 2.5 kg × Rp 10.000 = Rp 75.000)

✅ **Scenario 3: Pembayaran Beras - Tidak Terpengaruh**
1. Pilih "Bayar" → BERAS
2. Isi Jumlah Jiwa → 3
3. ✅ Field "Jumlah Beras" auto terisi: 7.5 kg
4. Tidak ada dropdown jenis beras (tidak perlu)
5. Simpan transaksi → ✅ Berhasil

✅ **Scenario 4: Ganti dari Beras ke Uang**
1. Pilih BERAS → isi jiwa 3 → beras: 7.5 kg
2. Ganti ke UANG
3. ✅ Dropdown jenis beras muncul (default: rice type pertama)
4. ✅ Field "Jumlah Uang" auto terisi sesuai jenis beras default

## Related Files

### Modified
- ✏️ `backend_laravel/app/Services/ZakatTransactionService.php`
  - `calculateSuggestedAmount()` - Fixed
  - `createTransaction()` - Fixed
  - `updateTransaction()` - Fixed

### Already Correct (No Changes)
- ✅ `frontend_flutter/lib/screens/transaction/add_transaction_screen.dart`
  - Auto-calculation logic sudah benar
  - Listeners sudah proper
- ✅ `frontend_flutter/lib/services/transaction_service.dart`
  - API call sudah proper

## Status: ✅ FIXED

Field "Jumlah Uang (Rp)" sekarang akan **otomatis terisi** saat:
1. User mengisi jumlah jiwa
2. User memilih jenis beras
3. User mengisi infaq (akan auto-add ke total)
4. User mengganti jenis beras (akan auto-recalculate)

Semua perhitungan sekarang menggunakan **harga dari jenis beras yang dipilih**, bukan lagi dari settings yang sudah dihapus!
