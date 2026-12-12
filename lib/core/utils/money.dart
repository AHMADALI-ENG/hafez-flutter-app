/// Thrown for amount text that cannot be parsed. Still a [FormatException].
class MoneyFormatException extends FormatException {
  const MoneyFormatException(
    super.message,
    super.source, {
    this.tooManyDecimals = false,
  });

  final bool tooManyDecimals;
}

/// Money helpers. Amounts are ALWAYS integer minor units (cents) - never double.
abstract final class Money {
  static const _exponents = {'JPY': 0, 'KRW': 0, 'KWD': 3, 'BHD': 3, 'OMR': 3};
  static const _symbols = {'USD': r'$', 'EUR': '€', 'GBP': '£'};

  /// Whole-unit currencies in everyday use: ".00" is never shown for them
  /// (they are still stored in minor units, matching ISO 4217).
  static const _hideZeroFraction = {'SYP'};

  static int exponent(String currency) =>
      _exponents[currency.toUpperCase()] ?? 2;

  /// Turns what a person typed into plain ASCII: Arabic-Indic digits become
  /// 0-9, Arabic separators and spaces are handled, and a lone decimal comma
  /// ("25,5") becomes a dot while thousands commas ("1,000") are removed.
  static String normalizeInput(String raw) {
    final buffer = StringBuffer();
    for (final unit in raw.trim().codeUnits) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(unit - 0x0660 + 0x30);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(unit - 0x06F0 + 0x30);
      } else if (unit == 0x066B) {
        buffer.write('.');
      } else if (unit == 0x066C || unit == 0x20 || unit == 0xA0) {
        // thousands separator or space: dropped
      } else {
        buffer.writeCharCode(unit);
      }
    }
    var text = buffer.toString();
    if (text.contains(',')) {
      if (text.contains('.')) {
        text = text.replaceAll(',', '');
      } else if (RegExp(r'^\d+,\d{1,2}$').hasMatch(text)) {
        text = text.replaceFirst(',', '.');
      } else {
        text = text.replaceAll(',', '');
      }
    }
    return text;
  }

  /// Parses user input like "12.99" into minor units without floating point.
  /// Throws [MoneyFormatException] on bad input or too many decimals.
  static int parseToMinor(String input, String currency) {
    final s = input.trim();
    final exp = exponent(currency);
    final m = RegExp(r'^(\d{1,9})(?:\.(\d+))?$').firstMatch(s);
    if (m == null) throw MoneyFormatException('Invalid amount', input);
    final whole = m.group(1)!;
    final frac = m.group(2) ?? '';
    if (frac.length > exp) {
      throw MoneyFormatException(
        'Too many decimals',
        input,
        tooManyDecimals: true,
      );
    }
    return int.parse(whole + frac.padRight(exp, '0'));
  }

  /// Plain text for an edit field: 2500 USD -> "25", 2550 -> "25.5" (no
  /// grouping, no symbol), so it can be parsed back with [parseToMinor].
  static String toInputText(int minor, String currency) {
    final exp = exponent(currency);
    var div = 1;
    for (var i = 0; i < exp; i++) {
      div *= 10;
    }
    final whole = minor ~/ div;
    final fraction = (minor % div).toString().padLeft(exp, '0');
    final trimmed = fraction.replaceFirst(RegExp(r'0+$'), '');
    return (exp == 0 || trimmed.isEmpty) ? '$whole' : '$whole.$trimmed';
  }

  /// 14285 USD -> "$142.85"; SAR/AED use the code: "SAR 142.85";
  /// 2500000 SYP -> "SYP 25,000".
  static String format(int minor, String currency) {
    final exp = exponent(currency);
    final neg = minor < 0;
    final abs = minor.abs();
    var div = 1;
    for (var i = 0; i < exp; i++) {
      div *= 10;
    }
    final code = currency.toUpperCase();
    final whole = (abs ~/ div).toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    final hideFraction =
        exp == 0 || (_hideZeroFraction.contains(code) && abs % div == 0);
    final frac = hideFraction ? '' : '.${(abs % div).toString().padLeft(exp, '0')}';
    final symbol = _symbols[code];
    final body = '$whole$frac';
    final text = symbol != null ? '$symbol$body' : '$code $body';
    return neg ? '-$text' : text;
  }
}
