import '../config/api_config.dart';
import '../models/zakat_distribution.dart';
import 'api_service.dart';

class ZakatDistributionService {
  // Get distribution summary for a year
  static Future<Map<String, dynamic>> getSummary(int year) async {
    try {
      final uri = Uri.parse(ApiConfig.zakatDistributionsSummary)
          .replace(queryParameters: {'year': year.toString()});

      final result = await ApiService.get(uri.toString());
      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Get distribution settings (asnaf percentages) for a year
  static Future<Map<String, dynamic>> getSettings(int year) async {
    try {
      final uri = Uri.parse(ApiConfig.zakatDistributionsSettings)
          .replace(queryParameters: {'year': year.toString()});

      final result = await ApiService.get(uri.toString());
      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Save distribution settings for a year - Admin only
  static Future<Map<String, dynamic>> saveSettings(
      int year, Map<String, double> percentagesMoney, Map<String, double> percentagesRice) async {
    try {
      final result = await ApiService.post(
        ApiConfig.zakatDistributionsSettings,
        {
          'year': year,
          'percentages_money': percentagesMoney,
          'percentages_rice': percentagesRice,
        },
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

  // Get distribution simulation details for a year
  static Future<Map<String, dynamic>> getSimulation(int year) async {
    try {
      final uri = Uri.parse(ApiConfig.zakatDistributionsSimulation)
          .replace(queryParameters: {'year': year.toString()});

      final result = await ApiService.get(uri.toString());
      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Execute distribution of zakat for a year - Admin only
  static Future<Map<String, dynamic>> executeDistribution(int year) async {
    try {
      final result = await ApiService.post(
        ApiConfig.zakatDistributionsExecute,
        {
          'year': year,
        },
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

  // Get distribution history list with filters
  static Future<Map<String, dynamic>> getHistory({
    int page = 1,
    int? year,
    String? search,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        if (year != null) 'year': year.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final uri = Uri.parse(ApiConfig.zakatDistributionsHistory)
          .replace(queryParameters: queryParams);

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true) {
        final history = (result['data'] as List)
            .map((json) => ZakatDistribution.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': history,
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
}
