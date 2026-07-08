import '../config/api_config.dart';
import '../models/zakat_settings.dart';
import 'api_service.dart';

class SettingsService {
  static Future<Map<String, dynamic>> getSettings() async {
    try {
      final result = await ApiService.get(ApiConfig.settings);

      if (result['success'] == true) {
        return {
          'success': true,
          'data': ZakatSettings.fromJson(result['data']),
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

  static Future<Map<String, dynamic>> updateSettings(
      Map<String, dynamic> data) async {
    try {
      final result = await ApiService.put(
        ApiConfig.settings,
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': ZakatSettings.fromJson(result['data']),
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
}
