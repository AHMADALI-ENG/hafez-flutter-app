import '../utils/money.dart';

/// Manual exchange rates. Every rate is "USD per 1 unit of the currency",
/// multiplied by 1,000,000 and stored as an integer (no floating point).
/// USD itself is the implicit pivot, so changing the base currency never
/// requires re-entering rates.
class CurrencyConverter {
  const CurrencyConverter(this._usdPerUnitScaled);

  static const int rateScale = 1000000;

  final Map<String, int> _usdPerUnitScaled;

  bool canConvert(String currency) => _rate(currency) != null;

  /// Converts minor units of [from] into minor units of [to], rounded half up.
  /// Returns null when a needed rate is missing.
  int? convert(int minor, {required String from, required String to}) {
    if (from == to) return minor;
    final rateFrom = _rate(from);
    final rateTo = _rate(to);
    if (rateFrom == null || rateTo == null) return null;

    // BigInt: amount x rate x 10^exp can exceed 64 bits for large values.
    final numerator = BigInt.from(minor) *
        BigInt.from(rateFrom) *
        BigInt.from(10).pow(Money.exponent(to));
    final denominator =
        BigInt.from(10).pow(Money.exponent(from)) * BigInt.from(rateTo);
    final two = BigInt.from(2);
    return ((numerator * two + denominator) ~/ (denominator * two)).toInt();
  }

  int? _rate(String currency) {
    if (currency == 'USD') return rateScale;
    final rate = _usdPerUnitScaled[currency];
    return (rate != null && rate > 0) ? rate : null;
  }
}

/// Starting rates, all editable later. Nothing is fetched from the internet.
/// - SAR and AED are officially pegged to the dollar (3.75 and 3.6725).
/// - SYP: 135 new pounds per USD, as given by the project owner (Dec 2026).
/// EUR and GBP float, so they have no default: until the user enters a rate,
/// subscriptions in those currencies are left out of converted totals.
abstract final class DefaultRates {
  static const Map<String, int> usdPerUnitScaled = <String, int>{
    'SAR': 266667,
    'AED': 272294,
    'SYP': 7407,
  };
}
