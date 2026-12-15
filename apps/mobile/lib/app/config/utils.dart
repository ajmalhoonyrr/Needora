import 'package:intl/intl.dart';

/// Small formatting helpers used across screens.
class Fmt {
  Fmt._();

  static final _money = NumberFormat('#,##0', 'en_US');

  /// 4100 -> "Rs 4,100"
  static String rs(num amount) => 'Rs ${_money.format(amount)}';

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String shortDate(DateTime d) => DateFormat('dd MMM').format(d);
  static String time(DateTime d) => DateFormat('h:mm a').format(d);

  /// 75 seconds -> "01:15"
  static String clock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// 2538 seconds -> "00:42:18"
  static String timer(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    return '$h:${clock(seconds % 3600)}';
  }
}

class Validators {
  Validators._();

  /// Pakistani mobile without the +92, e.g. 300 1234567.
  static String? pkPhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter your mobile number';
    if (digits.length != 10 || !digits.startsWith('3')) {
      return 'Enter a valid number like 300 1234567';
    }
    return null;
  }

  static String? required(String? value, [String field = 'This field']) {
    if ((value ?? '').trim().isEmpty) return '$field is required';
    return null;
  }

  static String? optionalEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(v);
    return ok ? null : 'Enter a valid email';
  }

  /// CNIC in the 35201-1234567-1 format.
  static String? cnic(String? value) {
    final ok = RegExp(r'^\d{5}-\d{7}-\d$').hasMatch((value ?? '').trim());
    return ok ? null : 'Use the format 35201-1234567-1';
  }

  static String? amount(String? value) {
    final n = int.tryParse((value ?? '').replaceAll(RegExp(r'\D'), ''));
    if (n == null || n <= 0) return 'Enter an amount';
    return null;
  }

  static int parseAmount(String value) => int.tryParse(value.replaceAll(RegExp(r'\D'), '')) ?? 0;
}
