import '../../../core/database/tables.dart';

/// Renewal date arithmetic. All dates are calendar dates (no time of day).
///
/// Dates are always computed from the ORIGINAL start date, never by chaining
/// ("add one month to the last date"), so a subscription started on Jan 31
/// renews Feb 28, then Mar 31 - not Feb 28, Mar 28, Apr 28...
abstract final class RenewalCalculator {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _monthsPerStep(BillingCycle cycle) => switch (cycle) {
        BillingCycle.weekly => 0,
        BillingCycle.monthly => 1,
        BillingCycle.quarterly => 3,
        BillingCycle.yearly => 12,
      };

  /// The n-th renewal; n = 0 is the start date itself.
  static DateTime renewalAt(DateTime start, BillingCycle cycle, int n) {
    if (n < 0) throw ArgumentError.value(n, 'n', 'must not be negative');
    final s = dateOnly(start);
    if (cycle == BillingCycle.weekly) {
      // DateTime() normalises day overflow and ignores DST shifts.
      return DateTime(s.year, s.month, s.day + 7 * n);
    }
    final totalMonths = (s.month - 1) + n * _monthsPerStep(cycle);
    final year = s.year + totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, s.day > lastDay ? lastDay : s.day);
  }

  /// First renewal on or after [today] (today counts if it is a renewal day).
  /// If the start date is still in the future, that is the next renewal.
  static DateTime nextRenewal({
    required DateTime start,
    required BillingCycle cycle,
    required DateTime today,
  }) {
    final s = dateOnly(start);
    final t = dateOnly(today);
    if (!t.isAfter(s)) return s;

    var n = _estimate(s, cycle, t);
    while (n > 0 && !renewalAt(s, cycle, n - 1).isBefore(t)) {
      n--;
    }
    while (renewalAt(s, cycle, n).isBefore(t)) {
      n++;
    }
    return renewalAt(s, cycle, n);
  }

  static int _estimate(DateTime s, BillingCycle cycle, DateTime t) {
    if (cycle == BillingCycle.weekly) {
      final days = DateTime.utc(t.year, t.month, t.day)
          .difference(DateTime.utc(s.year, s.month, s.day))
          .inDays;
      return days ~/ 7;
    }
    final months = (t.year - s.year) * 12 + t.month - s.month;
    return months ~/ _monthsPerStep(cycle);
  }

  /// Cost per month, rounded half up. Weekly uses 52 / 12 weeks per month.
  static int monthlyEquivalentMinor(int amountMinor, BillingCycle cycle) {
    return switch (cycle) {
      BillingCycle.monthly => amountMinor,
      BillingCycle.weekly => _roundedDiv(amountMinor * 52, 12),
      BillingCycle.quarterly => _roundedDiv(amountMinor, 3),
      BillingCycle.yearly => _roundedDiv(amountMinor, 12),
    };
  }

  static int _roundedDiv(int n, int d) => (2 * n + d) ~/ (2 * d);
}
