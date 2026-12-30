/// Pure Dart formatting utilities for Indian Rupees (₹) and grocery quantities.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats a rupee amount using Indian numbering commas (e.g., 125000 -> ₹1,25,000).
  /// Drops trailing `.00` for whole numbers unless [forceDecimals] is true.
  static String formatRupees(double amount, {bool forceDecimals = false}) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final rounded = (absVal * 100).round() / 100;
    final isWhole = (rounded - rounded.truncateToDouble()).abs() < 0.005;

    final intPart = rounded.truncate().toString();
    final formattedInt = _formatIndianInteger(intPart);

    String result;
    if (isWhole && !forceDecimals) {
      result = '₹$formattedInt';
    } else {
      final fixed = rounded.toStringAsFixed(2);
      final decimalPart = fixed.split('.')[1];
      result = '₹$formattedInt.$decimalPart';
    }

    return isNegative ? '-$result' : result;
  }

  /// Formats quantity cleanly: `1.0` -> `1`, `0.5` -> `0.5`, `250.0` -> `250`.
  static String formatQuantity(double quantity) {
    if ((quantity - quantity.roundToDouble()).abs() < 0.0001) {
      return quantity.round().toString();
    }
    var s = quantity.toStringAsFixed(2);
    while (s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('.')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }

  static String _formatIndianInteger(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      buffer.write(rest[i]);
      final remaining = rest.length - 1 - i;
      if (remaining > 0 && remaining % 2 == 0) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()},$lastThree';
  }
}
