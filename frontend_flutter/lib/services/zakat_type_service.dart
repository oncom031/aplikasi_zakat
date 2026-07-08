import '../config/api_config.dart';
import '../models/zakat_type.dart';
import 'api_service.dart';

class ZakatTypeService {
  static Future<Map<String, dynamic>> getZakatTypes() async {
    try {
      final result = await ApiService.get(ApiConfig.zakatTypes);

      if (result['success'] == true) {
        final types = (result['data'] as List)
            .map((json) => ZakatType.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': types,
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
