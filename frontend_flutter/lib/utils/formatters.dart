import 'package:intl/intl.dart';

class Formatters {
  // Currency formatter for Indonesian Rupiah
  static String currency(num amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount.toDouble());
  }

  // Number formatter with decimal
  static String decimal(num number, {int decimals = 2}) {
    return number.toDouble().toStringAsFixed(decimals);
  }

  // Number formatter without decimal
  static String number(int number) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(number);
  }

  // Date formatter - various formats
  static String date(String dateString, {String format = 'dd MMM yyyy'}) {
    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat(format, 'id_ID');
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }

  static String dateTime(String dateTimeString, {String format = 'dd MMM yyyy, HH:mm'}) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final formatter = DateFormat(format, 'id_ID');
      return formatter.format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  // Phone number formatter
  static String phone(String phone) {
    // Format: 0812-3456-7890
    if (phone.length >= 10) {
      return '${phone.substring(0, 4)}-${phone.substring(4, 8)}-${phone.substring(8)}';
    }
    return phone;
  }

  // Compact number (1000 -> 1K, 1000000 -> 1M)
  static String compactNumber(num number) {
    final doubleVal = number.toDouble();
    if (doubleVal >= 1000000) {
      return '${(doubleVal / 1000000).toStringAsFixed(1)}M';
    } else if (doubleVal >= 1000) {
      return '${(doubleVal / 1000).toStringAsFixed(1)}K';
    }
    return doubleVal.toStringAsFixed(0);
  }
}
