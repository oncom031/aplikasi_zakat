# Debug: Field Jumlah Uang Tidak Terisi Otomatis

## Improvements Applied

### 1. Enhanced Error Handling in `_calculateAmount()`
**Added:**
- Try-catch block untuk handle exceptions
- Safe parsing untuk suggestedRice dan suggestedMoney
- Error messages di info box jika gagal
- SnackBar notification jika ada exception

```dart
try {
  final result = await TransactionService.calculateAmount(...);
  
  if (result['success'] == true) {
    // Safe parsing with type checks
    final suggestedMoney = (data['suggested_money'] is num)
        ? (data['suggested_money'] as num).toDouble()
        : double.tryParse(data['suggested_money']?.toString() ?? '0') ?? 0.0;
    
    _amountMoneyController.text = totalMoney.toStringAsFixed(0);
  } else {
    // Show error in info box
    _calculationInfo = '⚠️ ${result['message']}';
  }
} catch (e) {
  // Show exception in info box and snackbar
  _calculationInfo = '⚠️ Error: $e';
  ScaffoldMessenger.of(context).showSnackBar(...);
}
```

### 2. Enhanced `_onNumberOfPeopleChanged()`
**Added validation:**
- Clear field saat jiwa kosong atau invalid
- Check rice type untuk payment uang
- Warning message jika rice type belum dipilih

```dart
// For uang payment, require rice type selection
if (_paymentType == PaymentType.uang && _selectedRiceType == null) {
  setState(() {
    _calculationInfo = '⚠️ Pilih jenis beras terlebih dahulu';
    _amountMoneyController.clear();
  });
  return;
}
```

### 3. Auto-Calculate After Rice Types Loaded
**Added trigger:**
- Setelah rice types loaded, check apakah user sudah isi jiwa
- Jika sudah, langsung trigger kalkulasi

```dart
Future<void> _loadRiceTypes() async {
  // ... load rice types
  
  // Auto-calculate if user already entered number of people
  if (_paymentType == PaymentType.uang && 
      _numberOfPeopleController.text.isNotEmpty &&
      _selectedRiceType != null) {
    final numberOfPeople = int.tryParse(_numberOfPeopleController.text);
    if (numberOfPeople != null && numberOfPeople > 0) {
      _calculateAmount(numberOfPeople);
    }
  }
}
```

## Debugging Steps

### Step 1: Check Backend API
Test calculate endpoint directly:

```bash
curl -X POST http://192.168.1.197:8000/api/v1/zakat-transactions/calculate \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "number_of_people": 10,
    "payment_type": "uang",
    "rice_type_id": 1
  }'
```

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "number_of_people": 10,
    "suggested_rice": 25.0,
    "suggested_money": 250000.0,
    "rice_per_person": 2.5,
    "price_per_kg": 10000.0,
    "rice_type_name": "Ekonomis"
  }
}
```

**Check:**
- ✅ API returns success: true
- ✅ suggested_money is numeric (not string)
- ✅ rice_type_name is present
- ✅ No errors in response

### Step 2: Check Rice Types Available
Pastikan ada rice types yang aktif:

```bash
curl http://192.168.1.197:8000/api/v1/rice-types
```

**Expected:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Ekonomis",
      "price_per_kg": 10000,
      "is_active": true
    }
  ]
}
```

**Check:**
- ✅ Ada minimal 1 rice type
- ✅ Rice type is_active = true
- ✅ price_per_kg adalah number

### Step 3: Check Flutter Logs
Run app dengan logs:

```bash
cd d:\aplikasi_zakat\frontend_flutter
flutter run --verbose
```

**Look for:**
1. Loading rice types:
   ```
   [log] Rice types loaded: [...]
   [log] Selected rice type: Ekonomis (ID: 1)
   ```

2. Number of people changed:
   ```
   [log] Number of people: 10
   [log] Payment type: uang
   [log] Rice type ID: 1
   ```

3. Calculate API call:
   ```
   [log] Calling calculate API...
   [log] Calculate result: {success: true, data: {...}}
   ```

4. Amount set:
   ```
   [log] Setting amount money: 250000
   [log] Info: 💰 Zakat: Rp 250.000
   ```

### Step 4: Add Debug Prints
Tambahkan sementara di `_calculateAmount()`:

```dart
Future<void> _calculateAmount(int numberOfPeople) async {
  print('=== CALCULATE START ===');
  print('Number of people: $numberOfPeople');
  print('Payment type: $_paymentType');
  print('Rice type ID: ${_selectedRiceType?.id}');
  print('Rice type name: ${_selectedRiceType?.name}');
  
  try {
    final result = await TransactionService.calculateAmount(
      numberOfPeople: numberOfPeople,
      paymentType: _paymentType,
      riceTypeId: _selectedRiceType?.id,
    );
    
    print('API Result: $result');
    
    if (result['success'] == true) {
      final data = result['data'];
      print('Data: $data');
      
      final suggestedMoney = (data['suggested_money'] is num)
          ? (data['suggested_money'] as num).toDouble()
          : double.tryParse(data['suggested_money']?.toString() ?? '0') ?? 0.0;
      
      print('Suggested money parsed: $suggestedMoney');
      
      // ... rest of code
      
      print('Amount controller text: ${_amountMoneyController.text}');
    }
  } catch (e, stack) {
    print('=== ERROR ===');
    print('Error: $e');
    print('Stack: $stack');
  }
  
  print('=== CALCULATE END ===');
}
```

### Step 5: Check UI State
Di Flutter DevTools:

1. **Widget Inspector:**
   - Check CustomTextField "Jumlah Uang"
   - Verify `enabled: false`
   - Check controller.text value

2. **Network Tab:**
   - Check calculate API call
   - Verify request payload
   - Verify response data

## Common Issues & Solutions

### Issue 1: Rice Types Empty
**Symptom:** Dropdown kosong atau tidak ada rice type

**Solution:**
```bash
# Check backend
php artisan db:seed --class=RiceTypeSeeder

# Or manual insert
INSERT INTO rice_types (name, price_per_kg, sort_order, is_active) 
VALUES ('Ekonomis', 10000, 1, 1);
```

### Issue 2: Calculate API Error 500
**Symptom:** API returns error 500

**Check backend logs:**
```bash
tail -f storage/logs/laravel.log
```

**Possible causes:**
- ZakatSetting 'fitrah_rice_per_person' not found
- RiceType not found
- Database connection error

**Solution:**
```bash
php artisan tinker
```
```php
// Set fitrah rice per person
App\Models\ZakatSetting::setValue('fitrah_rice_per_person', 2.5);

// Check rice types
App\Models\RiceType::active()->get();
```

### Issue 3: API Returns String Numbers
**Symptom:** suggested_money is "250000" (string) not 250000 (number)

**Already handled** with safe parsing:
```dart
final suggestedMoney = (data['suggested_money'] is num)
    ? (data['suggested_money'] as num).toDouble()
    : double.tryParse(data['suggested_money']?.toString() ?? '0') ?? 0.0;
```

### Issue 4: Listener Not Triggered
**Symptom:** Listener tidak fire saat isi jiwa

**Check:**
```dart
@override
void initState() {
  super.initState();
  _loadZakatTypes();
  _loadRiceTypes();
  _numberOfPeopleController.addListener(_onNumberOfPeopleChanged); // ✅ Must be here
  _infaqController.addListener(_onInfaqChanged); // ✅ Must be here
}
```

### Issue 5: TextField Disabled Before Value Set
**Symptom:** Field grey tapi kosong

**Already handled** with `enabled: false` yang set SETELAH controller punya value.

## Testing Checklist

### Test 1: Fresh Load
1. ✅ Open form
2. ✅ Select UANG
3. ✅ Check dropdown has rice types
4. ✅ Select rice type (e.g., Ekonomis)
5. ✅ Type 10 in Jumlah Jiwa
6. ✅ **EXPECT:** Field "Jumlah Uang" auto fills with 250000
7. ✅ **EXPECT:** Info box shows "💰 Zakat: Rp 250.000"

### Test 2: With Infaq
1. ✅ From Test 1
2. ✅ Type 10000 in Infaq field
3. ✅ **EXPECT:** Field "Jumlah Uang" updates to 260000
4. ✅ **EXPECT:** Info shows breakdown with infaq

### Test 3: Change Rice Type
1. ✅ From Test 1 or 2
2. ✅ Change rice type to Premium (Rp 15.000)
3. ✅ **EXPECT:** Field "Jumlah Uang" recalculates
4. ✅ **EXPECT:** Info updates with new rice type name

### Test 4: Switch Payment Type
1. ✅ Select BERAS first
2. ✅ Type 10 in Jumlah Jiwa
3. ✅ Field "Jumlah Beras" fills (e.g., 25 kg)
4. ✅ Switch to UANG
5. ✅ **EXPECT:** Field "Jumlah Uang" auto fills
6. ✅ **EXPECT:** Rice type dropdown appears

### Test 5: Error Handling
1. ✅ Disconnect WiFi
2. ✅ Try to fill form
3. ✅ **EXPECT:** Error message in info box
4. ✅ **EXPECT:** SnackBar shows error

## If Still Not Working

### Last Resort Debugging

Add this to `_onNumberOfPeopleChanged()`:

```dart
void _onNumberOfPeopleChanged() {
  print('>>> NUMBER OF PEOPLE CHANGED');
  print('Text: ${_numberOfPeopleController.text}');
  print('Payment type: $_paymentType');
  print('Rice type: ${_selectedRiceType?.name}');
  
  // ... rest of method
}
```

Then watch console when typing in Jumlah Jiwa field.

**If no logs appear:** Listener not attached
**If logs appear but calculate not called:** Logic issue
**If calculate called but field empty:** API or parsing issue

## Status

✅ Enhanced error handling
✅ Added validation checks
✅ Improved safe parsing
✅ Added debug logging points
✅ Documented troubleshooting steps

Next: Test on device and check logs for actual issue!
