import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/utils/money.dart';

void main() {
  group('Money.normalizeInput', () {
    test('plain numbers pass through', () {
      expect(Money.normalizeInput('25'), '25');
      expect(Money.normalizeInput(' 12.5 '), '12.5');
    });

    test('decimal comma becomes a dot, thousands commas are removed', () {
      expect(Money.normalizeInput('25,5'), '25.5');
      expect(Money.normalizeInput('1,50'), '1.50');
      expect(Money.normalizeInput('1,000'), '1000');
      expect(Money.normalizeInput('1,234.50'), '1234.50');
      expect(Money.normalizeInput('1 000'), '1000');
    });

    test('Arabic-Indic and Persian digits are converted', () {
      expect(Money.normalizeInput('٢٥٫٥'), '25.5');
      expect(Money.normalizeInput('١٢٣'), '123');
      expect(Money.normalizeInput('۱۲۳'), '123');
      expect(Money.normalizeInput('١٬٠٠٠'), '1000');
    });
  });

  group('Money.toInputText', () {
    test('round-trips with parseToMinor', () {
      for (final minor in [1, 5, 99, 100, 1599, 2550, 123456, 99999999]) {
        final text = Money.toInputText(minor, 'USD');
        expect(Money.parseToMinor(text, 'USD'), minor, reason: text);
      }
    });

    test('trims useless zeros', () {
      expect(Money.toInputText(2500, 'USD'), '25');
      expect(Money.toInputText(2550, 'USD'), '25.5');
      expect(Money.toInputText(5, 'USD'), '0.05');
      expect(Money.toInputText(2500000, 'SYP'), '25000');
      expect(Money.toInputText(500, 'JPY'), '500');
    });
  });

  group('Syrian pound (SYP)', () {
    test('whole amounts have no ".00"', () {
      expect(Money.format(2500000, 'SYP'), 'SYP 25,000');
      expect(Money.format(0, 'SYP'), 'SYP 0');
    });

    test('fractions are still shown when present', () {
      expect(Money.format(2500050, 'SYP'), 'SYP 25,000.50');
    });

    test('other currencies keep their decimals', () {
      expect(Money.format(2500, 'USD'), r'$25.00');
      expect(Money.format(2500, 'SAR'), 'SAR 25.00');
    });

    test('amount parsing works for SYP', () {
      expect(Money.parseToMinor('25000', 'SYP'), 2500000);
    });
  });

  group('MoneyFormatException', () {
    test('flags too many decimals', () {
      expect(
        () => Money.parseToMinor('1.999', 'USD'),
        throwsA(
          isA<MoneyFormatException>()
              .having((e) => e.tooManyDecimals, 'tooManyDecimals', isTrue),
        ),
      );
    });

    test('flags garbage as a plain format error', () {
      expect(
        () => Money.parseToMinor('abc', 'USD'),
        throwsA(
          isA<MoneyFormatException>()
              .having((e) => e.tooManyDecimals, 'tooManyDecimals', isFalse),
        ),
      );
    });
  });
}
