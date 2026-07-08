import '../config/api_config.dart';
import '../models/dashboard_stats.dart';
import 'api_service.dart';

class DashboardService {
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final result = await ApiService.get(ApiConfig.dashboard);
      
      if (result['success'] == true) {
        return {
          'success': true,
          'data': DashboardStats.fromJson(result['data']),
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
