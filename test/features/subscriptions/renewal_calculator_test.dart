import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/features/subscriptions/domain/renewal_calculator.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

DateTime next(DateTime start, BillingCycle cycle, DateTime today) =>
    RenewalCalculator.nextRenewal(start: start, cycle: cycle, today: today);

void main() {
  group('renewalAt (end-of-month handling)', () {
    test('monthly from the 31st clamps, then recovers', () {
      final start = d(2026, 1, 31);
      expect(RenewalCalculator.renewalAt(start, BillingCycle.monthly, 0), start);
      expect(RenewalCalculator.renewalAt(start, BillingCycle.monthly, 1), d(2026, 2, 28));
      expect(RenewalCalculator.renewalAt(start, BillingCycle.monthly, 2), d(2026, 3, 31));
      expect(RenewalCalculator.renewalAt(start, BillingCycle.monthly, 3), d(2026, 4, 30));
      expect(RenewalCalculator.renewalAt(start, BillingCycle.monthly, 12), d(2027, 1, 31));
    });

    test('leap year February', () {
      expect(
        RenewalCalculator.renewalAt(d(2028, 1, 31), BillingCycle.monthly, 1),
        d(2028, 2, 29),
      );
      expect(
        RenewalCalculator.renewalAt(d(2027, 1, 30), BillingCycle.monthly, 1),
        d(2027, 2, 28),
      );
    });

    test('yearly from Feb 29', () {
      final start = d(2024, 2, 29);
      expect(RenewalCalculator.renewalAt(start, BillingCycle.yearly, 1), d(2025, 2, 28));
      expect(RenewalCalculator.renewalAt(start, BillingCycle.yearly, 2), d(2026, 2, 28));
      expect(RenewalCalculator.renewalAt(start, BillingCycle.yearly, 4), d(2028, 2, 29));
    });

    test('quarterly', () {
      expect(
        RenewalCalculator.renewalAt(d(2025, 11, 30), BillingCycle.quarterly, 1),
        d(2026, 2, 28),
      );
      expect(
        RenewalCalculator.renewalAt(d(2025, 11, 30), BillingCycle.quarterly, 4),
        d(2026, 11, 30),
      );
      expect(
        RenewalCalculator.renewalAt(d(2026, 8, 31), BillingCycle.quarterly, 1),
        d(2026, 11, 30),
      );
    });

    test('weekly keeps the weekday across DST changes and year ends', () {
      final start = d(2025, 12, 28);
      expect(RenewalCalculator.renewalAt(start, BillingCycle.weekly, 1), d(2026, 1, 4));
      for (var n = 0; n <= 120; n++) {
        final date = RenewalCalculator.renewalAt(start, BillingCycle.weekly, n);
        expect(date.weekday, start.weekday, reason: 'n=$n');
        expect(date.hour, 0, reason: 'n=$n');
      }
    });

    test('negative n is rejected', () {
      expect(
        () => RenewalCalculator.renewalAt(d(2026, 1, 1), BillingCycle.monthly, -1),
        throwsArgumentError,
      );
    });

    test('time of day on the start date is ignored', () {
      final start = DateTime(2026, 1, 31, 23, 59);
      expect(
        RenewalCalculator.renewalAt(start, BillingCycle.monthly, 1),
        d(2026, 2, 28),
      );
    });
  });

  group('nextRenewal', () {
    test('a future start date is the next renewal', () {
      expect(next(d(2026, 6, 1), BillingCycle.monthly, d(2026, 3, 10)), d(2026, 6, 1));
    });

    test('today counts when it is the renewal day', () {
      expect(next(d(2026, 1, 15), BillingCycle.monthly, d(2026, 1, 15)), d(2026, 1, 15));
      expect(next(d(2026, 1, 15), BillingCycle.monthly, d(2026, 2, 15)), d(2026, 2, 15));
    });

    test('mid-cycle', () {
      expect(next(d(2026, 1, 15), BillingCycle.monthly, d(2026, 1, 16)), d(2026, 2, 15));
      expect(next(d(2026, 1, 15), BillingCycle.monthly, d(2026, 2, 16)), d(2026, 3, 15));
    });

    test('clamped months', () {
      expect(next(d(2026, 1, 31), BillingCycle.monthly, d(2026, 2, 1)), d(2026, 2, 28));
      expect(next(d(2026, 1, 31), BillingCycle.monthly, d(2026, 3, 1)), d(2026, 3, 31));
    });

    test('year boundary', () {
      expect(next(d(2025, 11, 20), BillingCycle.monthly, d(2025, 12, 21)), d(2026, 1, 20));
    });

    test('yearly', () {
      expect(next(d(2024, 3, 10), BillingCycle.yearly, d(2026, 3, 11)), d(2027, 3, 10));
      expect(next(d(2020, 2, 29), BillingCycle.yearly, d(2026, 3, 1)), d(2027, 2, 28));
    });

    test('weekly', () {
      // Mon 2026-01-05 -> next Monday after Wed 2026-01-07.
      expect(next(d(2026, 1, 5), BillingCycle.weekly, d(2026, 1, 7)), d(2026, 1, 12));
    });

    test('time of day on "today" is ignored', () {
      expect(
        next(d(2026, 1, 15), BillingCycle.monthly, DateTime(2026, 2, 15, 23, 59)),
        d(2026, 2, 15),
      );
    });

    test('matches a brute-force search for many starts, cycles and days', () {
      const offsets = [0, 1, 6, 7, 27, 28, 29, 30, 31, 59, 90, 180, 364, 365, 366, 400, 1000];
      for (final cycle in BillingCycle.values) {
        for (var i = 0; i < 366; i++) {
          final start = DateTime(2024, 1, 1 + i);
          for (final offset in offsets) {
            final today = DateTime(start.year, start.month, start.day + offset);
            var n = 0;
            while (RenewalCalculator.renewalAt(start, cycle, n).isBefore(today)) {
              n++;
            }
            final expected = RenewalCalculator.renewalAt(start, cycle, n);
            expect(
              next(start, cycle, today),
              expected,
              reason: '$cycle start=$start today=$today',
            );
          }
        }
      }
    });
  });

  group('monthlyEquivalentMinor', () {
    test('monthly is unchanged', () {
      expect(RenewalCalculator.monthlyEquivalentMinor(1599, BillingCycle.monthly), 1599);
    });

    test('weekly uses 52 / 12 weeks per month', () {
      expect(RenewalCalculator.monthlyEquivalentMinor(1000, BillingCycle.weekly), 4333);
      expect(RenewalCalculator.monthlyEquivalentMinor(100, BillingCycle.weekly), 433);
    });

    test('quarterly and yearly divide, rounding half up', () {
      expect(RenewalCalculator.monthlyEquivalentMinor(3000, BillingCycle.quarterly), 1000);
      expect(RenewalCalculator.monthlyEquivalentMinor(1000, BillingCycle.quarterly), 333);
      expect(RenewalCalculator.monthlyEquivalentMinor(12000, BillingCycle.yearly), 1000);
      expect(RenewalCalculator.monthlyEquivalentMinor(1999, BillingCycle.yearly), 167);
      expect(RenewalCalculator.monthlyEquivalentMinor(6, BillingCycle.yearly), 1);
    });
  });
}
