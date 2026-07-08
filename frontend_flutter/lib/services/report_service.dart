import '../config/api_config.dart';
import 'api_service.dart';

class ReportService {
  // Get annual report
  static Future<Map<String, dynamic>> getAnnualReport(int year) async {
    try {
      final uri = Uri.parse(ApiConfig.reportsAnnual)
          .replace(queryParameters: {'year': year.toString()});

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true) {
        return {
          'success': true,
          'data': result['data'],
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
