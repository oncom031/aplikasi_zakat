import '../utils/helpers.dart';

class ZakatType {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;

  ZakatType({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
  });

  factory ZakatType.fromJson(Map<String, dynamic> json) {
    return ZakatType(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      isActive: Helpers.toBool(json['is_active']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'is_active': isActive,
    };
  }
}
