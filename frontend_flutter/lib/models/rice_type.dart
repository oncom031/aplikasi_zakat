import '../utils/helpers.dart';

class RiceType {
  final int id;
  final String name;
  final double pricePerKg;
  final String formattedPrice;
  final int sortOrder;
  final bool isActive;

  RiceType({
    required this.id,
    required this.name,
    required this.pricePerKg,
    required this.formattedPrice,
    required this.sortOrder,
    required this.isActive,
  });

  factory RiceType.fromJson(Map<String, dynamic> json) {
    return RiceType(
      id: Helpers.toInt(json['id']),
      name: json['name'] as String,
      pricePerKg: Helpers.toDouble(json['price_per_kg']),
      formattedPrice: json['formatted_price'] as String,
      sortOrder: Helpers.toInt(json['sort_order']),
      isActive: Helpers.toBool(json['is_active']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price_per_kg': pricePerKg,
      'formatted_price': formattedPrice,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }
}
