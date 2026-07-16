/// Number-e comma boshanor (thousand separator) reusable helper.
/// External `intl` package na diye nijei banano, jate dependency kom thake.
class Formatters {
  Formatters._();

  static String currency(double amount) {
    final isNegative = amount < 0;
    final fixed = amount.abs().toStringAsFixed(0);
    final withCommas = _addThousandSeparators(fixed);
    return '${isNegative ? '-' : ''}৳$withCommas';
  }

  static String number(num value) {
    return _addThousandSeparators(value.toStringAsFixed(0));
  }

  static String _addThousandSeparators(String number) {
    final buffer = StringBuffer();
    final reversed = number.split('').reversed.toList();

    for (int i = 0; i < reversed.length; i++) {
      buffer.write(reversed[i]);
      final posFromEnd = i + 1;
      if (posFromEnd % 3 == 0 && i != reversed.length - 1) {
        buffer.write(',');
      }
    }

    return buffer.toString().split('').reversed.join();
  }
}