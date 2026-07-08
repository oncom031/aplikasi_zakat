import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // Load dari environment variable atau fallback ke development
  static String get baseUrl => 
    dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.197:8000/api';
  
  // Auth Endpoints
  static String get health => '$baseUrl/health';
  static String get login => '$baseUrl/v1/auth/login';
  static String get logout => '$baseUrl/v1/auth/logout';
  static String get logoutAll => '$baseUrl/v1/auth/logout-all';
  static String get profile => '$baseUrl/v1/auth/profile';
  static String get profileUpdate => '$baseUrl/v1/auth/profile/update';
  static String get refreshToken => '$baseUrl/v1/auth/refresh-token';
  
  // Dashboard
  static String get dashboard => '$baseUrl/v1/dashboard';
  
  // Zakat Types
  static String get zakatTypes => '$baseUrl/v1/zakat-types';
  
  // Rice Types
  static String get riceTypes => '$baseUrl/v1/rice-types';
  static String get riceTypesAll => '$baseUrl/v1/rice-types/all';
  static String riceTypeDetail(int id) => '$baseUrl/v1/rice-types/$id';
  static String riceTypeToggle(int id) => '$baseUrl/v1/rice-types/$id/toggle';
  
  // Zakat Transactions
  static String get zakatTransactions => '$baseUrl/v1/zakat-transactions';
  static String zakatTransactionDetail(int id) => '$baseUrl/v1/zakat-transactions/$id';
  static String get zakatTransactionCalculate => '$baseUrl/v1/zakat-transactions/calculate';
  
  // Reports
  static String get reportsAnnual => '$baseUrl/v1/reports/annual';
  
  // Settings
  static String get settings => '$baseUrl/v1/settings';
  
  // Mustahiks
  static String get mustahiks => '$baseUrl/v1/mustahiks';
  static String mustahikDetail(int id) => '$baseUrl/v1/mustahiks/$id';
  static String mustahikDeleteYearly(int id, int year) => '$baseUrl/v1/mustahiks/$id/year/$year';
  
  // Zakat Distributions
  static String get zakatDistributionsSummary => '$baseUrl/v1/zakat-distributions/summary';
  static String get zakatDistributionsSettings => '$baseUrl/v1/zakat-distributions/settings';
  static String get zakatDistributionsSimulation => '$baseUrl/v1/zakat-distributions/simulation';
  static String get zakatDistributionsExecute => '$baseUrl/v1/zakat-distributions/execute';
  static String get zakatDistributionsHistory => '$baseUrl/v1/zakat-distributions/history';
  
  // Users
  static String get users => '$baseUrl/v1/users';
  static String userDetail(int id) => '$baseUrl/v1/users/$id';
  static String userToggle(int id) => '$baseUrl/v1/users/$id/toggle';

  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> authHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };
  
  // Helper untuk check environment
  static String get environment => 
    dotenv.env['ENVIRONMENT'] ?? 'development';
  
  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
  static bool get isLocal => environment == 'local';
}
