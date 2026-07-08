import '../utils/helpers.dart';

class DashboardStats {
  final TodayStats today;
  final MonthStats month;
  final QuickInfo quickInfo;

  DashboardStats({
    required this.today,
    required this.month,
    required this.quickInfo,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      today: TodayStats.fromJson(json['today']),
      month: MonthStats.fromJson(json['month']),
      quickInfo: QuickInfo.fromJson(json['quick_info']),
    );
  }
}

class TodayStats {
  final int totalTransactions;
  final int totalPeople;
  final double totalMoney;
  final double totalRice;

  TodayStats({
    required this.totalTransactions,
    required this.totalPeople,
    required this.totalMoney,
    required this.totalRice,
  });

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      totalTransactions: Helpers.toInt(json['total_transactions']),
      totalPeople: Helpers.toInt(json['total_people']),
      totalMoney: Helpers.toDouble(json['total_money']),
      totalRice: Helpers.toDouble(json['total_rice']),
    );
  }
}

class MonthStats {
  final int totalTransactions;
  final int totalMuzakki;
  final double totalMoney;
  final double totalRice;
  final double trend;
  final String trendDirection;

  MonthStats({
    required this.totalTransactions,
    required this.totalMuzakki,
    required this.totalMoney,
    required this.totalRice,
    required this.trend,
    required this.trendDirection,
  });

  factory MonthStats.fromJson(Map<String, dynamic> json) {
    return MonthStats(
      totalTransactions: Helpers.toInt(json['total_transactions']),
      totalMuzakki: Helpers.toInt(json['total_muzakki']),
      totalMoney: Helpers.toDouble(json['total_money']),
      totalRice: Helpers.toDouble(json['total_rice']),
      trend: Helpers.toDouble(json['trend']),
      trendDirection: json['trend_direction'] as String,
    );
  }

  bool get isTrendUp => trendDirection == 'up';
  String get trendText => '${trend >= 0 ? '+' : ''}${trend.toStringAsFixed(1)}%';
}

class QuickInfo {
  final int totalMuzakki;
  final int totalAllTransactions;

  QuickInfo({
    required this.totalMuzakki,
    required this.totalAllTransactions,
  });

  factory QuickInfo.fromJson(Map<String, dynamic> json) {
    return QuickInfo(
      totalMuzakki: Helpers.toInt(json['total_muzakki']),
      totalAllTransactions: Helpers.toInt(json['total_all_transactions']),
    );
  }
}
