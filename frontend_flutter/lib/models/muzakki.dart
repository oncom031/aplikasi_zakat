import '../utils/helpers.dart';

class Muzakki {
  final int id;
  final String name;
  final String? nik;
  final String phone;
  final String address;
  final String? createdAt;

  Muzakki({
    required this.id,
    required this.name,
    this.nik,
    required this.phone,
    required this.address,
    this.createdAt,
  });

  factory Muzakki.fromJson(Map<String, dynamic> json) {
    return Muzakki(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      nik: json['nik'] as String?,
      phone: json['phone'] as String,
      address: json['address'] as String,
      createdAt: json['created_at'] as String?,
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
    };
  }
}
