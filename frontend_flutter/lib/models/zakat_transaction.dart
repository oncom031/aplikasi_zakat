import 'muzakki.dart';
import '../utils/helpers.dart';

class ZakatTransaction {
  final int id;
  final String transactionCode;
  final Muzakki? muzakki;
  final ZakatTypeInfo zakatType;
  final RiceTypeInfo? riceType;
  final String paymentType;
  final int numberOfPeople;
  final double amountRice;
  final double amountMoney;
  final double infaqAmount;
  final String formattedAmount;
  final String equivalentAmount;
  final String paymentDate;
  final String paymentDateFormatted;
  final String? notes;
  final RecordedByInfo recordedBy;
  final String createdAt;
  final String createdAtFormatted;

  ZakatTransaction({
    required this.id,
    required this.transactionCode,
    this.muzakki,
    required this.zakatType,
    this.riceType,
    required this.paymentType,
    required this.numberOfPeople,
    required this.amountRice,
    required this.amountMoney,
    required this.infaqAmount,
    required this.formattedAmount,
    required this.equivalentAmount,
    required this.paymentDate,
    required this.paymentDateFormatted,
    this.notes,
    required this.recordedBy,
    required this.createdAt,
    required this.createdAtFormatted,
  });

  factory ZakatTransaction.fromJson(Map<String, dynamic> json) {
    return ZakatTransaction(
      id: Helpers.toInt(json['id']),
      transactionCode: json['transaction_code'] as String,
      muzakki: json['muzakki'] != null ? Muzakki.fromJson(json['muzakki']) : null,
      zakatType: ZakatTypeInfo.fromJson(json['zakat_type']),
      riceType: json['rice_type'] != null ? RiceTypeInfo.fromJson(json['rice_type']) : null,
      paymentType: json['payment_type'] as String,
      numberOfPeople: Helpers.toInt(json['number_of_people']),
      amountRice: Helpers.toDouble(json['amount_rice']),
      amountMoney: Helpers.toDouble(json['amount_money']),
      infaqAmount: Helpers.toDouble(json['infaq_amount']),
      formattedAmount: json['formatted_amount'] as String,
      equivalentAmount: json['equivalent_amount'] as String,
      paymentDate: json['payment_date'] as String,
      paymentDateFormatted: json['payment_date_formatted'] as String,
      notes: json['notes'] as String?,
      recordedBy: RecordedByInfo.fromJson(json['recorded_by']),
      createdAt: json['created_at'] as String,
      createdAtFormatted: json['created_at_formatted'] as String,
    );
  }

  bool get isBeras => paymentType == 'beras';
  bool get isUang => paymentType == 'uang';
  bool get hasInfaq => infaqAmount > 0;
}

class ZakatTypeInfo {
  final int id;
  final String name;
  final String slug;

  ZakatTypeInfo({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ZakatTypeInfo.fromJson(Map<String, dynamic> json) {
    return ZakatTypeInfo(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }
}

class RiceTypeInfo {
  final int id;
  final String name;
  final double pricePerKg;

  RiceTypeInfo({
    required this.id,
    required this.name,
    required this.pricePerKg,
  });

  factory RiceTypeInfo.fromJson(Map<String, dynamic> json) {
    return RiceTypeInfo(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      pricePerKg: Helpers.toDouble(json['price_per_kg']),
    );
  }
}

class RecordedByInfo {
  final int id;
  final String name;
  final String role;

  RecordedByInfo({
    required this.id,
    required this.name,
    required this.role,
  });

  factory RecordedByInfo.fromJson(Map<String, dynamic> json) {
    return RecordedByInfo(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      role: json['role'] as String,
    );
  }
}
