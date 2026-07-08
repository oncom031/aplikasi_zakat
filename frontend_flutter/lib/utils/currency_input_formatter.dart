import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Currency input formatter for Indonesian Rupiah
/// Automatically formats input as user types: 10000 -> 10.000
class CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,###', 'id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remove all non-digit characters
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue();
    }

    // Parse to int and format
    final int value = int.parse(digitsOnly);
    final String formatted = _formatter.format(value);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Parse formatted string back to int
  static int parse(String formattedValue) {
    if (formattedValue.isEmpty) return 0;
    String digitsOnly = formattedValue.replaceAll(RegExp(r'[^\d]'), '');
    return int.tryParse(digitsOnly) ?? 0;
  }

  /// Format int to currency string
  static String format(int value) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(value);
  }
}

