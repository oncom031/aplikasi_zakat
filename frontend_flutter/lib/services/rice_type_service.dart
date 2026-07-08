import '../config/api_config.dart';
import '../models/rice_type.dart';
import 'api_service.dart';

class RiceTypeService {
  // Get all active rice types
  static Future<Map<String, dynamic>> getRiceTypes() async {
    try {
      final result = await ApiService.get(ApiConfig.riceTypes);

      if (result['success'] == true) {
        final riceTypes = (result['data'] as List)
            .map((json) => RiceType.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': riceTypes,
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

  // Get all rice types (including inactive) - Admin only
  static Future<Map<String, dynamic>> getAllRiceTypes() async {
    try {
      final result = await ApiService.get(ApiConfig.riceTypesAll);

      if (result['success'] == true) {
        final riceTypes = (result['data'] as List)
            .map((json) => RiceType.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': riceTypes,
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

  // Create new rice type - Admin only
  static Future<Map<String, dynamic>> createRiceType(Map<String, dynamic> data) async {
    try {
      final result = await ApiService.post(
        ApiConfig.riceTypes,
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': RiceType.fromJson(result['data']),
          'message': result['message'],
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

  // Update rice type - Admin only
  static Future<Map<String, dynamic>> updateRiceType(int id, Map<String, dynamic> data) async {
    try {
      final result = await ApiService.put(
        ApiConfig.riceTypeDetail(id),
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': RiceType.fromJson(result['data']),
          'message': result['message'],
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

  // Toggle active status - Admin only
  static Future<Map<String, dynamic>> toggleActive(int id) async {
    try {
      final result = await ApiService.post(
        ApiConfig.riceTypeToggle(id),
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

  // Delete rice type - Admin only
  static Future<Map<String, dynamic>> deleteRiceType(int id) async {
    try {
      final result = await ApiService.delete(
        ApiConfig.riceTypeDetail(id),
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
