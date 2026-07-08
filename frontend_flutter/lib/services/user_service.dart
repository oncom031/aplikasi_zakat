import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  // Get all users with optional filtering
  static Future<Map<String, dynamic>> getUsers({
    String? search,
    String? role,
    bool? isActive,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (role != null && role.isNotEmpty) {
        queryParams['role'] = role;
      }
      if (isActive != null) {
        queryParams['is_active'] = (isActive ? 1 : 0).toString();
      }

      final uri = Uri.parse(ApiConfig.users).replace(queryParameters: queryParams);

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true && result['data'] != null) {
        final list = (result['data'] as List)
            .map((item) => UserModel.fromJson(item))
            .toList();
        return {
          'success': true,
          'data': list,
          'meta': result['meta'],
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

  // Create new user (Admin only)
  static Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      final result = await ApiService.post(
        ApiConfig.users,
        userData,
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

  // Update user (Admin only)
  static Future<Map<String, dynamic>> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      final result = await ApiService.put(
        ApiConfig.userDetail(id),
        userData,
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

  // Delete user (Admin only)
  static Future<Map<String, dynamic>> deleteUser(int id) async {
    try {
      final result = await ApiService.delete(
        ApiConfig.userDetail(id),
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

  // Toggle user active status (Admin only)
  static Future<Map<String, dynamic>> toggleUserStatus(int id) async {
    try {
      final result = await ApiService.post(
        ApiConfig.userToggle(id),
        {},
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
}
