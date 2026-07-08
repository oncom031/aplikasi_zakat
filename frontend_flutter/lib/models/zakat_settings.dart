import '../utils/helpers.dart';

class ZakatSettings {
  final double fitrahRicePerPerson;

  ZakatSettings({
    required this.fitrahRicePerPerson,
  });

  factory ZakatSettings.fromJson(Map<String, dynamic> json) {
    return ZakatSettings(
      fitrahRicePerPerson: Helpers.toDouble(json['fitrah_rice_per_person']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fitrah_rice_per_person': fitrahRicePerPerson,
    };
  }

  // Calculate suggested rice amount
  double calculateRiceAmount(int people) {
    return people * fitrahRicePerPerson;
  }
}
