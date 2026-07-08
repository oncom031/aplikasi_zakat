import '../utils/helpers.dart';

class MustahikYearlyStatus {
  final int? id;
  final int year;
  final String asnafCategory;
  final String status;
  final String? notes;

  MustahikYearlyStatus({
    this.id,
    required this.year,
    required this.asnafCategory,
    required this.status,
    this.notes,
  });

  factory MustahikYearlyStatus.fromJson(Map<String, dynamic> json) {
    return MustahikYearlyStatus(
      id: json['id'] != null ? Helpers.toInt(json['id']) : null,
      year: Helpers.toInt(json['year']),
      asnafCategory: json['asnaf_category'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'asnaf_category': asnafCategory,
      'status': status,
      'notes': notes,
    };
  }
}

class Mustahik {
  final int id;
  final String name;
  final String? nik;
  final String? phone;
  final String? address;
  final String? createdAt;
  
  // Specific year status fields (if retrieved)
  final int? year;
  final String? asnafCategory;
  final String? status;
  final String? notes;
  final List<MustahikYearlyStatus>? allYearlyStatuses;

  Mustahik({
    required this.id,
    required this.name,
    this.nik,
    this.phone,
    this.address,
    this.createdAt,
    this.year,
    this.asnafCategory,
    this.status,
    this.notes,
    this.allYearlyStatuses,
  });

  factory Mustahik.fromJson(Map<String, dynamic> json) {
    List<MustahikYearlyStatus>? statuses;
    if (json['all_yearly_statuses'] != null) {
      statuses = (json['all_yearly_statuses'] as List)
          .map((i) => MustahikYearlyStatus.fromJson(i as Map<String, dynamic>))
          .toList();
    }

    return Mustahik(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      nik: json['nik'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      createdAt: json['created_at'] as String?,
      year: json['year'] != null ? Helpers.toInt(json['year']) : null,
      asnafCategory: json['asnaf_category'] as String?,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
      allYearlyStatuses: statuses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nik': nik,
      'phone': phone,
      'address': address,
      'created_at': createdAt,
      'year': year,
      'asnaf_category': asnafCategory,
      'status': status,
      'notes': notes,
      'all_yearly_statuses': allYearlyStatuses?.map((s) => s.toJson()).toList(),
    };
  }
}
