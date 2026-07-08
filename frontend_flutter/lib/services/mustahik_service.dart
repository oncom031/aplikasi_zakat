import '../config/api_config.dart';
import '../models/mustahik.dart';
import 'api_service.dart';

class MustahikService {
  // Get mustahiks list with filters
  static Future<Map<String, dynamic>> getMustahiks({
    int page = 1,
    String? search,
    int? year,
    String? asnafCategory,
    String? status,
    bool yearOnly = true,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'year': (year ?? DateTime.now().year).toString(),
        'year_only': yearOnly ? '1' : '0',
        if (search != null && search.isNotEmpty) 'search': search,
        if (asnafCategory != null && asnafCategory.isNotEmpty) 'asnaf_category': asnafCategory,
        if (status != null && status.isNotEmpty) 'status': status,
      };

      final uri = Uri.parse(ApiConfig.mustahiks)
          .replace(queryParameters: queryParams);

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true) {
        final mustahiks = (result['data'] as List)
            .map((json) => Mustahik.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': mustahiks,
          'meta': result['meta'],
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

  // Get mustahik detail
  static Future<Map<String, dynamic>> getMustahikDetail(int id, {int? year}) async {
    try {
      final queryParams = {
        if (year != null) 'year': year.toString(),
      };

      final uri = Uri.parse(ApiConfig.mustahikDetail(id))
          .replace(queryParameters: queryParams);

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true) {
        return {
          'success': true,
          'data': Mustahik.fromJson(result['data']),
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

  // Create mustahik
  static Future<Map<String, dynamic>> createMustahik(Map<String, dynamic> data) async {
    try {
      final result = await ApiService.post(
        ApiConfig.mustahiks,
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': Mustahik.fromJson(result['data']),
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

  // Update mustahik
  static Future<Map<String, dynamic>> updateMustahik(int id, Map<String, dynamic> data) async {
    try {
      final result = await ApiService.put(
        ApiConfig.mustahikDetail(id),
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': Mustahik.fromJson(result['data']),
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

  // Delete mustahik profile and all history
  static Future<Map<String, dynamic>> deleteMustahik(int id) async {
    try {
      final result = await ApiService.delete(
        ApiConfig.mustahikDetail(id),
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

  // Delete only specific yearly status
  static Future<Map<String, dynamic>> deleteYearlyStatus(int id, int year) async {
    try {
      final result = await ApiService.delete(
        ApiConfig.mustahikDeleteYearly(id, year),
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
