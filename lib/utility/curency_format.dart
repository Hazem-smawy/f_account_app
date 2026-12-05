import 'package:intl/intl.dart' as intl;

class GlobalUtitlity {
  static const int moneyDecimalDigits = 2;

  static String formatNumberString({required String number}) {
    final parsed = double.tryParse(number.replaceAll(',', '').trim()) ?? 0.0;
    return formatNumberDouble(number: parsed);
  }

  static String formatNumberDouble({required double number}) {
    return intl.NumberFormat('#,##0.0#', 'en_US').format(number);
  }

  /// Formats a stored amount for the money text field, e.g. 1500.0 -> "1,500"
  /// and 10.95 -> "10.95".
  static String formatMoneyInput({required double number}) {
    return intl.NumberFormat('#,##0.##', 'en_US').format(number);
  }

  /// Converts a calculator result into money field text, or "" when the
  /// result is not a usable amount.
  static String moneyFromCalculator(String answer) {
    final value = double.tryParse(answer.replaceAll(',', ''));
    if (value == null || value.isNaN || value.isInfinite) return '';
    return formatMoneyInput(number: value.abs());
  }
}
