# Field "Jumlah Uang (Rp)" - Readonly & Auto Calculate

## Perubahan
Field **"Jumlah Uang (Rp)"** sekarang **READONLY** (tidak bisa diedit manual) dan **otomatis terisi/update** berdasarkan:
1. Jumlah Jiwa
2. Jenis Beras yang dipilih
3. Infaq/Shadaqah (jika diisi)

## User Experience Flow

### Contoh Skenario
```
User melakukan pembayaran zakat dengan UANG:

1. Pilih Jenis Bayar: UANG
   → Dropdown "Jenis Beras" muncul (wajib diisi)

2. Pilih Jenis Beras: Ekonomis (Rp 10.000/kg)
   → Belum ada kalkulasi

3. Isi Jumlah Jiwa: 3
   → ✅ Field "Jumlah Uang (Rp)" AUTO TERISI: 75.000
   → Kalkulasi: 3 jiwa × 2.5 kg × Rp 10.000 = Rp 75.000
   
   Info Box tampil:
   💰 Zakat: Rp 75.000
   📦 Berdasarkan: Ekonomis

4. Isi Infaq/Shadaqah: 10.000
   → ✅ Field "Jumlah Uang (Rp)" AUTO UPDATE: 85.000
   
   Info Box update:
   💰 Zakat: Rp 75.000
   💝 Infaq: Rp 10.000
   ━━━━━━━━━━━━━━━━
   ✅ TOTAL: Rp 85.000
   📦 Berdasarkan: Ekonomis

5. Ganti Jenis Beras: Premium (Rp 15.000/kg)
   → ✅ Field "Jumlah Uang (Rp)" AUTO UPDATE: 122.500
   
   Kalkulasi: 3 jiwa × 2.5 kg × Rp 15.000 + Rp 10.000 = Rp 122.500
   
   Info Box update:
   💰 Zakat: Rp 112.500
   💝 Infaq: Rp 10.000
   ━━━━━━━━━━━━━━━━
   ✅ TOTAL: Rp 122.500
   📦 Berdasarkan: Premium
```

## Technical Implementation

### 1. CustomTextField Widget Update
**File:** `lib/widgets/custom_text_field.dart`

**Added:**
```dart
final bool enabled;  // New parameter

const CustomTextField({
  ...
  this.enabled = true,  // Default enabled
  ...
});

// In build method:
TextFormField(
  enabled: enabled,  // Apply enabled state
  decoration: InputDecoration(
    fillColor: enabled ? Colors.white : Colors.grey.shade100,  // Visual indicator
    ...
  ),
)
```

**Behavior:**
- `enabled: false` → Field readonly, background abu-abu muda
- `enabled: true` → Field editable, background putih (default)

### 2. Add Transaction Screen Update
**File:** `lib/screens/transaction/add_transaction_screen.dart`

#### Field Jumlah Uang - Readonly
```dart
CustomTextField(
  label: 'Jumlah Uang (Rp) *',
  hint: 'Auto terisi setelah isi jumlah jiwa',
  controller: _amountMoneyController,
  validator: (value) => Validators.amountMoney(value, isRequired: true),
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  enabled: false, // ✅ READONLY - Cannot be edited manually
),
```

#### Enhanced Calculation Info
```dart
// Build detailed calculation info with breakdown
String info = '💰 Zakat: ${Formatters.currency(suggestedMoney)}';
if (infaqAmount > 0) {
  info += '\n💝 Infaq: ${Formatters.currency(infaqAmount)}';
  info += '\n━━━━━━━━━━━━━━━━';
  info += '\n✅ TOTAL: ${Formatters.currency(totalMoney)}';
}
if (riceTypeName != null) {
  info += '\n📦 Berdasarkan: $riceTypeName';
}
```

#### Better Info Box Styling
```dart
Container(
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [Colors.green.shade50, Colors.green.shade100],
    ),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: Colors.green.shade300, width: 1),
  ),
  child: Row(
    children: [
      Icon(Icons.calculate, color: Colors.green.shade700),
      Expanded(
        child: Text(
          calculationInfo,
          style: TextStyle(
            color: Colors.green.shade900,
            fontWeight: FontWeight.w500,
            height: 1.5,  // Better line spacing
          ),
        ),
      ),
    ],
  ),
)
```

### 3. Auto-Calculate Triggers
Field "Jumlah Uang" akan otomatis update saat:

✅ **User mengisi Jumlah Jiwa**
```dart
_numberOfPeopleController.addListener(_onNumberOfPeopleChanged);
```

✅ **User memilih/mengganti Jenis Beras**
```dart
DropdownButtonFormField<RiceType>(
  onChanged: (value) {
    setState(() {
      _selectedRiceType = value;
      // Trigger recalculation
      if (_numberOfPeopleController.text.isNotEmpty) {
        _calculateAmount(numberOfPeople);
      }
    });
  },
)
```

✅ **User mengisi/mengubah Infaq**
```dart
_infaqController.addListener(_onInfaqChanged);

void _onInfaqChanged() {
  if (_paymentType == PaymentType.uang && ...) {
    _calculateAmount(numberOfPeople);
  }
}
```

✅ **User ganti dari BERAS ke UANG**
```dart
_buildPaymentTypeCard(
  onTap: () {
    setState(() {
      _paymentType = type;
      // Recalculate when switching payment type
      if (_numberOfPeopleController.text.isNotEmpty) {
        _calculateAmount(numberOfPeople);
      }
    });
  },
)
```

## Formula Kalkulasi

### Zakat (Tanpa Infaq)
```
Jumlah Zakat = Jumlah Jiwa × Zakat per Jiwa (kg) × Harga Beras (Rp/kg)

Contoh:
= 3 jiwa × 2.5 kg × Rp 10.000/kg
= Rp 75.000
```

### Total (Dengan Infaq)
```
Total = Jumlah Zakat + Infaq

Contoh:
= Rp 75.000 + Rp 10.000
= Rp 85.000
```

## UI States

### State 1: Initial (Belum isi jiwa)
```
[ Jumlah Uang (Rp) * ]
[ Auto terisi setelah isi jumlah jiwa ]  ← Disabled, abu-abu
```

### State 2: Setelah isi jiwa (tanpa infaq)
```
[ Jumlah Uang (Rp) * ]
[ 75000 ]  ← Disabled, abu-abu

ℹ️ Info Box:
💰 Zakat: Rp 75.000
📦 Berdasarkan: Ekonomis
```

### State 3: Setelah isi infaq
```
[ Jumlah Uang (Rp) * ]
[ 85000 ]  ← Disabled, abu-abu

ℹ️ Info Box:
💰 Zakat: Rp 75.000
💝 Infaq: Rp 10.000
━━━━━━━━━━━━━━━━
✅ TOTAL: Rp 85.000
📦 Berdasarkan: Ekonomis
```

## Validation

Field tetap divalidasi meskipun readonly:
```dart
validator: (value) => Validators.amountMoney(value, isRequired: true)
```

Ini memastikan field tidak kosong saat submit (harus sudah ada kalkulasi).

## Benefits

### 1. ✅ Tidak Ada Kesalahan Input
User tidak bisa input jumlah salah secara manual.

### 2. ✅ Konsisten dengan Jenis Beras
Jumlah selalu sesuai dengan harga jenis beras yang dipilih.

### 3. ✅ Transparansi
Info box menunjukkan breakdown detail:
- Berapa zakat
- Berapa infaq
- Berapa total
- Berdasarkan jenis beras apa

### 4. ✅ UX yang Jelas
Background abu-abu mengindikasikan field readonly (tidak bisa diedit).

### 5. ✅ Auto-Sync
Semua perubahan (jiwa, jenis beras, infaq) langsung sync ke field jumlah uang.

## Comparison: BERAS vs UANG Payment

### Pembayaran BERAS
```
[ Jumlah Beras (kg) * ]
[ 7.5 ]  ← EDITABLE (user bisa ubah)

ℹ️ Setara: Rp 75.000
```
→ Field beras tetap **editable** karena user mungkin bayar beras beda jumlah.

### Pembayaran UANG
```
[ Jumlah Uang (Rp) * ]
[ 75000 ]  ← READONLY (auto calculate)

ℹ️ 💰 Zakat: Rp 75.000
   📦 Berdasarkan: Ekonomis
```
→ Field uang **readonly** karena nilai harus exact sesuai kalkulasi.

## Testing Checklist

✅ **Test 1: Basic Auto-Calculate**
1. Pilih UANG
2. Pilih Ekonomis (Rp 10.000)
3. Isi jiwa: 3
4. ✅ Jumlah Uang = Rp 75.000 (readonly)
5. ✅ Info: "💰 Zakat: Rp 75.000"

✅ **Test 2: With Infaq**
1. Dari test 1
2. Isi infaq: Rp 10.000
3. ✅ Jumlah Uang update = Rp 85.000
4. ✅ Info: "💰 Zakat: Rp 75.000 | 💝 Infaq: Rp 10.000 | ✅ TOTAL: Rp 85.000"

✅ **Test 3: Change Rice Type**
1. Dari test 2
2. Ganti ke Premium (Rp 15.000)
3. ✅ Jumlah Uang update = Rp 122.500
4. ✅ Info update dengan harga baru

✅ **Test 4: Field Readonly**
1. Try tap field "Jumlah Uang"
2. ✅ Keyboard tidak muncul
3. ✅ Background abu-abu (visual indicator)

✅ **Test 5: Clear Infaq**
1. Dari test 2 (ada infaq Rp 10.000)
2. Hapus isi field infaq
3. ✅ Jumlah Uang update = Rp 75.000 (kembali ke zakat saja)
4. ✅ Info kembali tanpa breakdown infaq

## Related Files

### Modified
- ✏️ `lib/widgets/custom_text_field.dart` - Added `enabled` parameter
- ✏️ `lib/screens/transaction/add_transaction_screen.dart` - Set field readonly, enhanced info

### Already Correct
- ✅ `lib/services/transaction_service.dart` - Calculate API call
- ✅ `backend_laravel/app/Services/ZakatTransactionService.php` - Calculation logic

## Status: ✅ IMPLEMENTED

Field "Jumlah Uang (Rp)" sekarang:
- **Readonly** (tidak bisa diedit manual)
- **Auto-calculate** berdasarkan jiwa + jenis beras
- **Auto-update** saat ganti jenis beras atau tambah infaq
- **Clear info** dengan breakdown detail
