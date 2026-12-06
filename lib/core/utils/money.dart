/// Money helpers. Amounts are ALWAYS integer minor units (cents) - never double.
abstract final class Money {
  static const _exponents = {'JPY': 0, 'KRW': 0, 'KWD': 3, 'BHD': 3, 'OMR': 3};
  static const _symbols = {'USD': r'$', 'EUR': '€', 'GBP': '£'};

  static int exponent(String currency) =>
      _exponents[currency.toUpperCase()] ?? 2;

  /// Parses user input like "12.99" into minor units without floating point.
  /// Throws [FormatException] on bad input or too many decimals.
  static int parseToMinor(String input, String currency) {
    final s = input.trim();
    final exp = exponent(currency);
    final m = RegExp(r'^(\d{1,9})(?:\.(\d+))?$').firstMatch(s);
    if (m == null) throw FormatException('Invalid amount', input);
    final whole = m.group(1)!;
    final frac = m.group(2) ?? '';
    if (frac.length > exp) throw FormatException('Too many decimals', input);
    return int.parse(whole + frac.padRight(exp, '0'));
  }

  /// 14285 USD -> "$142.85"; SAR/AED use the code: "SAR 142.85".
  static String format(int minor, String currency) {
    final exp = exponent(currency);
    final neg = minor < 0;
    final abs = minor.abs();
    var div = 1;
    for (var i = 0; i < exp; i++) {
      div *= 10;
    }
    final whole = (abs ~/ div).toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    final frac = exp == 0 ? '' : '.${(abs % div).toString().padLeft(exp, '0')}';
    final code = currency.toUpperCase();
    final symbol = _symbols[code];
    final body = '$whole$frac';
    final text = symbol != null ? '$symbol$body' : '$code $body';
    return neg ? '-$text' : text;
  }
}
