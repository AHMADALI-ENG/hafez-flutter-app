import 'package:flutter/foundation.dart' show immutable;

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/fx/currency_converter.dart';
import 'renewal_calculator.dart';

@immutable
class MonthlySummary {
  const MonthlySummary({
    required this.totalMinor,
    required this.currency,
    required this.includedCount,
    required this.excludedCount,
  });

  final int totalMinor;
  final String currency;

  /// Active subscriptions counted in [totalMinor].
  final int includedCount;

  /// Active subscriptions left out because no exchange rate is set.
  final int excludedCount;

  int get activeCount => includedCount + excludedCount;
}

/// Monthly cost of all ACTIVE subscriptions, converted to [baseCurrency].
MonthlySummary computeMonthlySummary({
  required Iterable<Subscription> subscriptions,
  required CurrencyConverter converter,
  required String baseCurrency,
}) {
  var total = 0;
  var included = 0;
  var excluded = 0;
  for (final s in subscriptions) {
    if (s.deletedAt != null || s.status != SubscriptionStatus.active) continue;
    final monthly =
        RenewalCalculator.monthlyEquivalentMinor(s.amountMinor, s.billingCycle);
    final converted =
        converter.convert(monthly, from: s.currencyCode, to: baseCurrency);
    if (converted == null) {
      excluded++;
    } else {
      total += converted;
      included++;
    }
  }
  return MonthlySummary(
    totalMinor: total,
    currency: baseCurrency,
    includedCount: included,
    excludedCount: excluded,
  );
}
