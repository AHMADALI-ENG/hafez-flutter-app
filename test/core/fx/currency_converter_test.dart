import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/fx/currency_converter.dart';

void main() {
  const converter = CurrencyConverter(DefaultRates.usdPerUnitScaled);

  test('same currency is returned unchanged', () {
    expect(converter.convert(1234, from: 'EUR', to: 'EUR'), 1234);
    expect(converter.convert(1234, from: 'USD', to: 'USD'), 1234);
  });

  test('SAR is pegged: 375 SAR = 100 USD', () {
    expect(converter.convert(37500, from: 'SAR', to: 'USD'), 10000);
  });

  test('AED is pegged: 367.25 AED = 100 USD (within one cent)', () {
    final usd = converter.convert(36725, from: 'AED', to: 'USD')!;
    expect(usd, closeTo(10000, 1));
  });

  test('SYP default is about 135 new pounds per dollar', () {
    // 13,500 SYP (1,350,000 minor) is about 100 USD.
    final usd = converter.convert(1350000, from: 'SYP', to: 'USD')!;
    expect(usd, closeTo(10000, 5));
    // 100 USD is about 13,500 SYP.
    final syp = converter.convert(10000, from: 'USD', to: 'SYP')!;
    expect(syp, closeTo(1350000, 200));
  });

  test('default SYP rate really means ~135 per dollar', () {
    final perUsd =
        CurrencyConverter.rateScale / DefaultRates.usdPerUnitScaled['SYP']!;
    expect(perUsd, closeTo(135, 0.1));
  });

  test('currencies without a rate cannot be converted', () {
    expect(converter.canConvert('EUR'), isFalse);
    expect(converter.canConvert('USD'), isTrue);
    expect(converter.canConvert('SYP'), isTrue);
    expect(converter.convert(1000, from: 'EUR', to: 'USD'), isNull);
    expect(converter.convert(1000, from: 'USD', to: 'GBP'), isNull);
  });

  test('a zero or negative rate is treated as missing', () {
    const bad = CurrencyConverter(<String, int>{'EUR': 0, 'GBP': -5});
    expect(bad.canConvert('EUR'), isFalse);
    expect(bad.canConvert('GBP'), isFalse);
  });

  test('rounds half up', () {
    // 0.5 USD per XXX: 3 minor XXX = 1.5 minor USD -> 2.
    const half = CurrencyConverter(<String, int>{'XXX': 500000});
    expect(half.convert(3, from: 'XXX', to: 'USD'), 2);
    expect(half.convert(2, from: 'XXX', to: 'USD'), 1);
  });

  test('very large amounts do not overflow', () {
    const eur = CurrencyConverter(<String, int>{'EUR': 1080000});
    expect(
      eur.convert(99999999999, from: 'EUR', to: 'USD'),
      107999999999,
    );
  });

  test('cross rates go through the dollar', () {
    // 100 SAR -> AED: 100 / 3.75 * 3.6725 = 97.93
    final aed = converter.convert(10000, from: 'SAR', to: 'AED')!;
    expect(aed, closeTo(9793, 2));
  });
}
