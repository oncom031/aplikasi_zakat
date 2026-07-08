import '../config/api_config.dart';
import '../models/zakat_transaction.dart';
import 'api_service.dart';

class TransactionService {
  // Get transactions with filters
  static Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    String? search,
    String? type,
    String? from,
    String? to,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (type != null && type != 'all') 'type': type,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      };

      final uri = Uri.parse(ApiConfig.zakatTransactions)
          .replace(queryParameters: queryParams);

      final result = await ApiService.get(uri.toString());

      if (result['success'] == true) {
        final transactions = (result['data'] as List)
            .map((json) => ZakatTransaction.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': transactions,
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

  // Get transaction detail
  static Future<Map<String, dynamic>> getTransactionDetail(int id) async {
    try {
      final result = await ApiService.get(ApiConfig.zakatTransactionDetail(id));

      if (result['success'] == true) {
        return {
          'success': true,
          'data': ZakatTransaction.fromJson(result['data']),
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

  // Create transaction
  static Future<Map<String, dynamic>> createTransaction(
      Map<String, dynamic> data) async {
    try {
      final result = await ApiService.post(
        ApiConfig.zakatTransactions,
        data,
        requiresAuth: true,
      );

      if (result['success'] == true) {
        return {
          'success': true,
          'data': ZakatTransaction.fromJson(result['data']),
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

  // Calculate suggested amount
  static Future<Map<String, dynamic>> calculateAmount({
    required int numberOfPeople,
    required String paymentType,
    int? riceTypeId,
  }) async {
    try {
      final data = {
        'number_of_people': numberOfPeople,
        'payment_type': paymentType,
      };
      
      if (riceTypeId != null) {
        data['rice_type_id'] = riceTypeId;
      }

      final result = await ApiService.post(
        ApiConfig.zakatTransactionCalculate,
        data,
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
