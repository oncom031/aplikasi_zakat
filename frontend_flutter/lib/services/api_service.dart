import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  // Get token from storage
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // Save token to storage
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // Remove token from storage
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }
  
  // Save user data
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(userData));
  }
  
  // Get user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }
  
  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
  
  // Health check
  static Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.health),
        headers: ApiConfig.headers,
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }
  
  // Generic GET request with auth
  static Future<Map<String, dynamic>> get(String url) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan',
        };
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.authHeaders(token),
      );
      
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Generic POST request
  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    try {
      final headers = requiresAuth
          ? ApiConfig.authHeaders(await getToken() ?? '')
          : ApiConfig.headers;
      
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
      
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Generic PUT request
  static Future<Map<String, dynamic>> put(
    String url,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    try {
      String? authToken;
      
      if (requiresAuth) {
        authToken = await getToken();
        if (authToken == null) {
          return {
            'success': false,
            'message': 'Token tidak ditemukan',
          };
        }
      }

      final response = await http.put(
        Uri.parse(url),
        headers: requiresAuth 
            ? ApiConfig.authHeaders(authToken!)
            : ApiConfig.headers,
        body: jsonEncode(body),
      );
      
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Generic DELETE request
  static Future<Map<String, dynamic>> delete(
    String url,
    {bool requiresAuth = false}
  ) async {
    try {
      String? authToken;
      
      if (requiresAuth) {
        authToken = await getToken();
        if (authToken == null) {
          return {
            'success': false,
            'message': 'Token tidak ditemukan',
          };
        }
      }

      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.authHeaders(authToken!),
      );
      
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // POST Multipart Request (For file upload)
  static Future<Map<String, dynamic>> postMultipart({
    required String url,
    required Map<String, String> fields,
    String? filePath,
    String fileKey = 'avatar',
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan',
        };
      }

      final request = http.MultipartRequest('POST', Uri.parse(url));
      
      // Set Auth headers
      final authHeaders = ApiConfig.authHeaders(token);
      request.headers.addAll(authHeaders);
      request.headers['Accept'] = 'application/json';

      // Add fields
      request.fields.addAll(fields);

      // Add file if path is not null
      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath(fileKey, filePath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Handle response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data is Map<String, dynamic> ? data : {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Terjadi kesalahan',
          'errors': data['errors'] ?? {},
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error parsing response: $e',
      };
    }
  }
}
