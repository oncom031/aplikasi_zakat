import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String deviceName = 'flutter-app',
  }) async {
    try {
      final result = await ApiService.post(
        ApiConfig.login,
        {
          'email': email,
          'password': password,
          'device_name': deviceName,
        },
      );
      
      if (result['success'] == true) {
        // Save token and user data
        final token = result['data']['token'];
        final user = result['data']['user'];
        
        await ApiService.saveToken(token);
        await ApiService.saveUserData(user);
        
        return {
          'success': true,
          'message': result['message'] ?? 'Login berhasil',
          'user': user,
        };
      } else {
        return result;
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Logout
  static Future<Map<String, dynamic>> logout() async {
    try {
      final result = await ApiService.post(
        ApiConfig.logout,
        {},
        requiresAuth: true,
      );
      
      // Clear local storage regardless of API response
      await ApiService.removeToken();
      
      return {
        'success': true,
        'message': result['message'] ?? 'Logout berhasil',
      };
    } catch (e) {
      // Still clear local storage on error
      await ApiService.removeToken();
      
      return {
        'success': true,
        'message': 'Logout berhasil',
      };
    }
  }
  
  // Get Profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final result = await ApiService.get(ApiConfig.profile);
      
      if (result['success'] == true) {
        // Update stored user data
        await ApiService.saveUserData(result['data']);
      }
      
      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
  
  // Check if logged in
  static Future<bool> isLoggedIn() async {
    return await ApiService.isLoggedIn();
  }
  
  // Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    return await ApiService.getUserData();
  }

  // Update Profile
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? password,
    String? passwordConfirmation,
    String? avatarPath,
  }) async {
    try {
      final fields = {
        'name': name,
        'email': email,
        'phone': phone ?? '',
      };

      if (password != null && password.isNotEmpty) {
        fields['password'] = password;
        fields['password_confirmation'] = passwordConfirmation ?? '';
      }

      final result = await ApiService.postMultipart(
        url: ApiConfig.profileUpdate,
        fields: fields,
        filePath: avatarPath,
        fileKey: 'avatar',
      );

      if (result['success'] == true) {
        // Save the updated user data locally
        await ApiService.saveUserData(result['data']);
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}
