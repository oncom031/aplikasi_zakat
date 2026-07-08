import '../utils/helpers.dart';

class ZakatDistribution {
  final int? id;
  final int mustahikId;
  final String mustahikName;
  final String? nik;
  final String asnafCategory;
  final int year;
  final double amountMoney;
  final double amountRice;
  final String? notes;
  final String? recordedBy;
  final String? distributedAt;
  final bool isCustom;

  ZakatDistribution({
    this.id,
    required this.mustahikId,
    required this.mustahikName,
    this.nik,
    required this.asnafCategory,
    required this.year,
    required this.amountMoney,
    required this.amountRice,
    this.notes,
    this.recordedBy,
    this.distributedAt,
    this.isCustom = false,
  });

  factory ZakatDistribution.fromJson(Map<String, dynamic> json) {
    return ZakatDistribution(
      id: json['id'] != null ? Helpers.toInt(json['id']) : null,
      mustahikId: Helpers.toInt(json['mustahik_id']),
      mustahikName: json['mustahik_name'] as String? ?? json['name'] as String? ?? '',
      nik: json['nik'] as String?,
      asnafCategory: json['asnaf_category'] as String? ?? '',
      year: json['year'] != null ? Helpers.toInt(json['year']) : DateTime.now().year,
      amountMoney: Helpers.toDouble(json['amount_money'] ?? json['allocated_money']),
      amountRice: Helpers.toDouble(json['amount_rice'] ?? json['allocated_rice']),
      notes: json['notes'] as String?,
      recordedBy: json['recorded_by'] as String?,
      distributedAt: json['distributed_at'] as String?,
      isCustom: json['is_custom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mustahik_id': mustahikId,
      'mustahik_name': mustahikName,
      'nik': nik,
      'asnaf_category': asnafCategory,
      'year': year,
      'amount_money': amountMoney,
      'amount_rice': amountRice,
      'notes': notes,
      'recorded_by': recordedBy,
      'distributed_at': distributedAt,
      'is_custom': isCustom,
    };
  }
}
