import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/utils/money.dart';

void main() {
  group('Money.parseToMinor', () {
    test('parses whole and decimal amounts', () {
      expect(Money.parseToMinor('142.85', 'USD'), 14285);
      expect(Money.parseToMinor('20', 'USD'), 2000);
      expect(Money.parseToMinor('9.9', 'USD'), 990);
    });
    test('rejects bad input and extra decimals', () {
      expect(() => Money.parseToMinor('1.999', 'USD'), throwsFormatException);
      expect(() => Money.parseToMinor('abc', 'USD'), throwsFormatException);
      expect(() => Money.parseToMinor('-5', 'USD'), throwsFormatException);
    });
    test('avoids floating point error (0.1 + 0.2 case)', () {
      expect(
        Money.parseToMinor('0.10', 'USD') + Money.parseToMinor('0.20', 'USD'),
        30,
      );
    });
  });

  group('Money.format', () {
    test('formats symbols and codes', () {
      expect(Money.format(14285, 'USD'), r'$142.85');
      expect(Money.format(123456789, 'EUR'), '€1,234,567.89');
      expect(Money.format(1499, 'SAR'), 'SAR 14.99');
      expect(Money.format(5, 'USD'), r'$0.05');
    });
  });
}
