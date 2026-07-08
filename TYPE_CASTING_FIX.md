# Type Casting Error Fix

## Problem
Flutter was throwing runtime error:
```
Error: type 'String' is not a subtype of type 'num' in type cast
```

This occurred because JSON responses from the backend sometimes return numeric values as strings, especially when Laravel returns database values or calculations.

## Root Cause
Direct type casting like `(json['field'] as num).toDouble()` fails when the API returns:
- String "123" instead of number 123
- String "12.5" instead of number 12.5
- Integer when double is expected
- Double when integer is expected

## Solution
Created `Helpers` utility class with safe type conversion functions:

### Helpers Functions
```dart
class Helpers {
  /// Safely convert dynamic value to double
  static double toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  /// Safely convert dynamic value to int
  static int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  /// Safely convert dynamic value to bool
  static bool toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  /// Safely get string value
  static String toStr(dynamic value, {String defaultValue = ''}) {
    if (value == null) return defaultValue;
    return value.toString();
  }
}
```

## Files Fixed

### Models Updated
All model `fromJson` methods now use Helpers for safe type conversion:

1. **zakat_transaction.dart**
   - `ZakatTransaction.fromJson()` - id, numberOfPeople, amountRice, amountMoney, infaqAmount
   - `ZakatTypeInfo.fromJson()` - id
   - `RiceTypeInfo.fromJson()` - id, pricePerKg
   - `RecordedByInfo.fromJson()` - id

2. **rice_type.dart**
   - `RiceType.fromJson()` - id, pricePerKg, sortOrder, isActive

3. **dashboard_stats.dart**
   - `TodayStats.fromJson()` - totalTransactions, totalPeople, totalMoney, totalRice
   - `MonthStats.fromJson()` - totalTransactions, totalMuzakki, totalMoney, totalRice, trend
   - `QuickInfo.fromJson()` - totalMuzakki, totalAllTransactions

4. **zakat_settings.dart**
   - `ZakatSettings.fromJson()` - ricePricePerKg, fitrahRicePerPerson

5. **muzakki.dart**
   - `Muzakki.fromJson()` - id

6. **zakat_type.dart**
   - `ZakatType.fromJson()` - id, isActive

## Benefits

### 1. Robust Type Handling
- Handles string numbers: "123" → 123
- Handles mixed types: int ↔ double conversion
- Handles nulls: null → 0 or false
- No runtime crashes from type mismatches

### 2. Consistent Behavior
- All models use the same safe parsing logic
- Predictable default values (0 for numbers, false for bools)
- Reduces defensive code throughout the app

### 3. Backend Flexibility
- Backend can return numbers as strings or numbers
- Laravel's JSON encoding variations don't break the app
- Database numeric types (decimal, integer) handled seamlessly

## Usage Example

### Before (Unsafe)
```dart
factory ZakatTransaction.fromJson(Map<String, dynamic> json) {
  return ZakatTransaction(
    id: json['id'] as int, // ❌ Crashes if json['id'] is "123"
    amountMoney: (json['amount_money'] as num).toDouble(), // ❌ Crashes if "12000"
  );
}
```

### After (Safe)
```dart
factory ZakatTransaction.fromJson(Map<String, dynamic> json) {
  return ZakatTransaction(
    id: Helpers.toInt(json['id']), // ✅ Works with "123" or 123
    amountMoney: Helpers.toDouble(json['amount_money']), // ✅ Works with "12000" or 12000
  );
}
```

## Testing
After this fix, test:
1. Dashboard loading (DashboardStats parsing)
2. Transaction list (ZakatTransaction parsing)
3. Add transaction form (RiceType parsing, calculation)
4. Rice types management (RiceType CRUD)
5. Settings screen (ZakatSettings parsing)

All should work without type casting errors, regardless of whether the backend returns numbers as strings or actual numeric types.

## Related Files
- `lib/utils/helpers.dart` - Safe type conversion utilities
- All model files in `lib/models/` - Updated to use Helpers
- `API_SERVICE_CONSISTENCY.md` - API service standardization
