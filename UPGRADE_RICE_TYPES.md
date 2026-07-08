# Upgrade Guide: Multiple Rice Types & Infaq Feature

## Perubahan Fitur

### 1. Multiple Rice Types
- Harga beras sekarang bisa lebih dari 1 jenis
- Setiap jenis beras punya nama dan harga sendiri
- Contoh: Beras Premium (Rp 15.000/kg), Beras Medium (Rp 12.000/kg)
- Saat bayar uang, pilih jenis beras dulu untuk kalkulasi yang akurat

### 2. Infaq/Shadaqah
- Ada field tambahan untuk infaq/shadaqah
- Otomatis ditambahkan ke jumlah uang
- Contoh: Zakat 3 jiwa × Rp 15.000 × 2.5kg = Rp 112.500 + Infaq Rp 10.000 = **Rp 122.500**

### 3. Perubahan Harga Tidak Affect Transaksi Lama
- Transaksi sudah tersimpan dengan amount final
- Ubah harga beras hanya affect transaksi baru
- Data historis tetap aman

## Backend Changes

### Database Migrations

```bash
cd d:\aplikasi_zakat\backend_laravel

# Run migration baru
php artisan migrate

# Run seeder untuk rice types
php artisan db:seed --class=RiceTypeSeeder
```

Ini akan:
1. Create table `rice_types`
2. Add columns ke `zakat_transactions`:
   - `rice_type_id` (nullable) - jenis beras yang dipilih
   - `infaq_amount` (decimal) - jumlah infaq

### New Files Created

**Models:**
- `app/Models/RiceType.php`

**Controllers:**
- `app/Http/Controllers/Api/V1/RiceTypeController.php`

**Seeders:**
- `database/seeders/RiceTypeSeeder.php`

**Migrations:**
- `database/migrations/2024_01_01_000009_create_rice_types_table.php`

### Modified Files

**Models:**
- `app/Models/ZakatTransaction.php` - added rice_type_id, infaq_amount

**Services:**
- `app/Services/ZakatTransactionService.php` - update calculation logic

**Controllers:**
- `app/Http/Controllers/Api/V1/ZakatTransactionController.php` - update calculate method

**Routes:**
- `routes/api/v1.php` - added GET /rice-types

### New API Endpoint

```
GET /api/v1/rice-types
```

Response:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Beras Premium (IR64)",
      "price_per_kg": 15000,
      "formatted_price": "Rp 15.000",
      "sort_order": 1
    },
    {
      "id": 2,
      "name": "Beras Medium",
      "price_per_kg": 12000,
      "formatted_price": "Rp 12.000",
      "sort_order": 2
    }
  ]
}
```

### Updated Calculate Endpoint

```
POST /api/v1/zakat-transactions/calculate
```

Request:
```json
{
  "number_of_people": 3,
  "payment_type": "uang",
  "rice_type_id": 1  // NEW - optional
}
```

Response:
```json
{
  "success": true,
  "data": {
    "number_of_people": 3,
    "suggested_rice": 7.5,
    "suggested_money": 112500,  // 3 × 15000 × 2.5
    "rice_per_person": 2.5,
    "price_per_kg": 15000,
    "rice_type_name": "Beras Premium (IR64)"
  }
}
```

### Updated Create Transaction

```
POST /api/v1/zakat-transactions
```

Request (payment type = uang):
```json
{
  "muzakki_name": "Ahmad",
  "muzakki_phone": "08123456789",
  "muzakki_address": "Jakarta",
  "zakat_type_id": 1,
  "rice_type_id": 1,           // NEW - which rice type
  "payment_type": "uang",
  "number_of_people": 3,
  "amount_money": 122500,       // zakat + infaq
  "infaq_amount": 10000,        // NEW - infaq amount
  "payment_date": "2026-06-24"
}
```

## Frontend Changes (TODO)

### Models to Create/Update

1. **RiceType Model** (`lib/models/rice_type.dart`)
```dart
class RiceType {
  final int id;
  final String name;
  final double pricePerKg;
  final String formattedPrice;
  
  // ... fromJson, etc
}
```

2. **Update ZakatTransaction Model**
- Add `RiceType? riceType`
- Add `double infaqAmount`

### Services to Update

1. **Create RiceTypeService** (`lib/services/rice_type_service.dart`)
```dart
static Future<List<RiceType>> getRiceTypes()
```

2. **Update TransactionService**
- `calculateAmount()` - add `riceTypeId` parameter
- `createTransaction()` - add `rice_type_id` and `infaq_amount` fields

### UI Changes in Add Transaction Screen

1. **Add Rice Type Dropdown** (after zakat type, before jumlah jiwa)
```dart
DropdownButtonFormField<RiceType>(
  label: 'Jenis Beras *',
  items: riceTypes,
  // ...
)
```

2. **Add Infaq Field** (after amount field)
```dart
CustomTextField(
  label: 'Infaq/Shadaqah (Rp)',
  hint: 'Opsional',
  controller: _infaqController,
  keyboardType: TextInputType.number,
)
```

3. **Update Calculation Logic**
```dart
// When user changes rice type or infaq:
- Recalculate suggested amount based on selected rice type
- Add infaq to total (only for payment type = uang)
- Show breakdown: "Zakat: Rp 112.500 + Infaq: Rp 10.000 = Total: Rp 122.500"
```

### Calculation Flow (Payment Type = Uang)

```
1. User pilih jenis beras: "Beras Premium" (Rp 15.000/kg)
2. User isi jumlah jiwa: 3
3. System calculate: 3 × 2.5kg × Rp 15.000 = Rp 112.500
4. User isi infaq (optional): Rp 10.000
5. System auto-fill jumlah uang: Rp 122.500
6. Show info: "Zakat Fitrah: Rp 112.500 + Infaq: Rp 10.000"
```

## Testing

### Backend Testing

```bash
# Test rice types endpoint
curl http://192.168.1.197:8000/api/v1/rice-types

# Test calculate with rice type
curl -X POST http://192.168.1.197:8000/api/v1/zakat-transactions/calculate \
  -H "Content-Type: application/json" \
  -d '{"number_of_people": 3, "payment_type": "uang", "rice_type_id": 1}'

# Test create transaction with infaq
curl -X POST http://192.168.1.197:8000/api/v1/zakat-transactions \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "muzakki_name": "Test",
    "muzakki_phone": "08123456789",
    "muzakki_address": "Test Address",
    "zakat_type_id": 1,
    "rice_type_id": 1,
    "payment_type": "uang",
    "number_of_people": 3,
    "amount_money": 122500,
    "infaq_amount": 10000,
    "payment_date": "2026-06-24"
  }'
```

### Frontend Testing

1. Load rice types on form init
2. Select different rice types → amount should recalculate
3. Change number of people → amount should recalculate based on selected rice
4. Add infaq → total should update
5. Submit transaction → verify rice_type_id and infaq_amount saved

## Admin Management (Future)

Nanti bisa ditambahkan di settings:
- Manage Rice Types (CRUD)
- Add/Edit/Delete/Activate/Deactivate rice types
- Set default rice type
- Reorder rice types

## Notes

- **Backward Compatible:** Transaksi lama tanpa rice_type_id tetap bisa ditampilkan
- **Optional Fields:** rice_type_id dan infaq_amount optional (nullable)
- **Default Behavior:** Jika tidak pilih rice type, pakai setting default
- **Historical Data:** Perubahan harga tidak affect transaksi yang sudah ada

---

**Status:** Backend Complete ✅ | Frontend TODO ⏳

**Next Steps:**
1. Run migrations: `php artisan migrate`
2. Run seeder: `php artisan db:seed --class=RiceTypeSeeder`
3. Test API endpoints
4. Update Flutter frontend (models, services, UI)
