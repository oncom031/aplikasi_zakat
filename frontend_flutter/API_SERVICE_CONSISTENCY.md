# API Service Consistency Guide

## ✅ Standard API Methods

### ApiService Methods
All API calls should use these standardized methods:

```dart
// GET request
ApiService.get(String url)
// Auto includes auth token, no parameters needed

// POST request  
ApiService.post(
  String url,
  Map<String, dynamic> body,
  {bool requiresAuth = false}
)

// PUT request
ApiService.put(
  String url,
  Map<String, dynamic> body,
  {bool requiresAuth = false}
)

// DELETE request
ApiService.delete(
  String url,
  {bool requiresAuth = false}
)
```

## 📋 Service Files Checklist

### ✅ Compliant Services

1. **auth_service.dart** ✅
   - login: `ApiService.post()` without auth
   - logout: `ApiService.post()` with auth
   - profile: `ApiService.get()`

2. **dashboard_service.dart** ✅
   - getDashboard: `ApiService.get()`

3. **transaction_service.dart** ✅
   - getTransactions: `ApiService.get()`
   - createTransaction: `ApiService.post(..., requiresAuth: true)`
   - calculateAmount: `ApiService.post(..., requiresAuth: true)`

4. **zakat_type_service.dart** ✅
   - getZakatTypes: `ApiService.get()`

5. **rice_type_service.dart** ✅
   - getRiceTypes: `ApiService.get()`
   - getAllRiceTypes: `ApiService.get()`
   - createRiceType: `ApiService.post(..., requiresAuth: true)`
   - updateRiceType: `ApiService.put(..., requiresAuth: true)`
   - deleteRiceType: `ApiService.delete(..., requiresAuth: true)`
   - toggleActive: `ApiService.post(..., requiresAuth: true)`

6. **settings_service.dart** ✅
   - getSettings: `ApiService.get()`
   - updateSettings: `ApiService.put(..., requiresAuth: true)`

7. **report_service.dart** ✅
   - getAnnualReport: `ApiService.get()`

## 🎯 Best Practices

### ✅ DO:
```dart
// For authenticated endpoints
final result = await ApiService.post(
  ApiConfig.someEndpoint,
  data,
  requiresAuth: true,
);

// For public endpoints  
final result = await ApiService.post(
  ApiConfig.login,
  credentials,
);

// GET always includes token automatically
final result = await ApiService.get(ApiConfig.dashboard);
```

### ❌ DON'T:
```dart
// DON'T manually get token
final token = await ApiService.getToken();
ApiService.post(url, data, token: token); // OLD WAY - WRONG!

// DON'T pass token directly
ApiService.put(url, data, token: myToken); // DEPRECATED!
```

## 🔧 ApiService Implementation

### Methods Signature:

```dart
class ApiService {
  // Token management
  static Future<String?> getToken() async { ... }
  static Future<void> saveToken(String token) async { ... }
  static Future<void> removeToken() async { ... }
  
  // HTTP Methods
  static Future<Map<String, dynamic>> get(String url) { ... }
  
  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body,
    {bool requiresAuth = false}
  ) { ... }
  
  static Future<Map<String, dynamic>> put(
    String url,
    Map<String, dynamic> body,
    {bool requiresAuth = false}
  ) { ... }
  
  static Future<Map<String, dynamic>> delete(
    String url,
    {bool requiresAuth = false}
  ) { ... }
  
  // Response handler
  static Map<String, dynamic> _handleResponse(http.Response response) { ... }
}
```

## 📊 Consistency Matrix

| Service | Methods | Auth Handling | Status |
|---------|---------|---------------|--------|
| api_service | get, post, put, delete | ✅ Standardized | ✅ |
| auth_service | login, logout, profile | ✅ Consistent | ✅ |
| dashboard_service | getDashboard | ✅ Uses get() | ✅ |
| transaction_service | getTransactions, create, calculate | ✅ requiresAuth parameter | ✅ |
| zakat_type_service | getZakatTypes | ✅ Uses get() | ✅ |
| rice_type_service | CRUD operations | ✅ requiresAuth parameter | ✅ |
| settings_service | get, update | ✅ requiresAuth parameter | ✅ |
| report_service | getAnnualReport | ✅ Uses get() | ✅ |

## 🔍 Common Patterns

### Pattern 1: Simple GET (with auto auth)
```dart
static Future<Map<String, dynamic>> getData() async {
  try {
    final result = await ApiService.get(ApiConfig.endpoint);
    
    if (result['success'] == true) {
      return {
        'success': true,
        'data': ModelName.fromJson(result['data']),
      };
    }
    return result;
  } catch (e) {
    return {
      'success': false,
      'message': 'Error: $e',
    };
  }
}
```

### Pattern 2: POST/PUT with Auth
```dart
static Future<Map<String, dynamic>> saveData(Map<String, dynamic> data) async {
  try {
    final result = await ApiService.post(
      ApiConfig.endpoint,
      data,
      requiresAuth: true, // <-- Always explicit
    );
    
    if (result['success'] == true) {
      return {
        'success': true,
        'data': ModelName.fromJson(result['data']),
        'message': result['message'],
      };
    }
    return result;
  } catch (e) {
    return {
      'success': false,
      'message': 'Error: $e',
    };
  }
}
```

### Pattern 3: DELETE with Auth
```dart
static Future<Map<String, dynamic>> deleteData(int id) async {
  try {
    final result = await ApiService.delete(
      ApiConfig.endpointDetail(id),
      requiresAuth: true,
    );
    
    return result;
  } catch (e) {
    return {
      'success': false,
      'message': 'Error: $e',
    };
  }
}
```

## 🚫 Anti-Patterns (Avoid These!)

### ❌ Manual Token Management
```dart
// BAD - Don't do this!
final token = await ApiService.getToken();
if (token == null) return {'success': false};
final result = await ApiService.post(url, data, token: token);
```

### ❌ Inconsistent Error Handling
```dart
// BAD - Different error format
return {
  'error': true,  // Should be 'success': false
  'msg': 'Error', // Should be 'message': 'Error'
};
```

### ❌ Not Using requiresAuth Parameter
```dart
// BAD - Manually handling auth
final headers = await _getAuthHeaders();
final response = await http.post(url, headers: headers);

// GOOD - Use requiresAuth
ApiService.post(url, data, requiresAuth: true);
```

## 🔄 Migration Checklist

If you find old code, migrate using this checklist:

- [ ] Remove manual `getToken()` calls
- [ ] Remove `token: token` parameters
- [ ] Use `requiresAuth: true` for authenticated endpoints
- [ ] Use `requiresAuth: false` or omit for public endpoints
- [ ] Ensure consistent error response format
- [ ] Test all API calls after migration

## 📦 Response Format

All services should return consistent format:

### Success Response:
```dart
{
  'success': true,
  'data': <Model or List>,
  'message': 'Optional success message',
}
```

### Error Response:
```dart
{
  'success': false,
  'message': 'Error description',
  'errors': {}, // Optional validation errors
}
```

## 🧪 Testing

To verify consistency:

1. **Check all service files**:
   ```bash
   grep -r "token: token" lib/services/
   # Should return nothing
   ```

2. **Check requiresAuth usage**:
   ```bash
   grep -r "requiresAuth" lib/services/
   # Should show consistent usage
   ```

3. **Run the app**:
   ```bash
   flutter run
   # Should compile without errors
   ```

---

**Status**: ✅ All Services Consistent
**Last Updated**: 2024-06-24
**Maintained by**: Development Team
