import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/fx/currency_converter.dart';
import '../../../core/fx/exchange_rate_repository.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/settings/settings_repository.dart';
import '../data/category_repository.dart';
import '../data/subscription_repository.dart';
import '../domain/monthly_summary.dart';
import '../domain/service_template.dart';
import '../domain/subscription_filter.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => DriftSubscriptionRepository(ref.watch(databaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(ref.watch(databaseProvider)),
);

final exchangeRateRepositoryProvider = Provider<ExchangeRateRepository>(
  (ref) => ExchangeRateRepository(ref.watch(databaseProvider)),
);

final subscriptionsProvider = StreamProvider<List<Subscription>>(
  (ref) => ref.watch(subscriptionRepositoryProvider).watchAll(),
);

final subscriptionByIdProvider =
    StreamProvider.family<Subscription?, String>(
  (ref, id) => ref.watch(subscriptionRepositoryProvider).watchById(id),
);

final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

final exchangeRatesProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(exchangeRateRepositoryProvider).watchRates(),
);

/// Currency totals are shown in. Falls back to USD.
final baseCurrencyProvider = FutureProvider<String>((ref) async {
  final saved =
      await ref.watch(settingsRepositoryProvider).get(SettingKeys.baseCurrency);
  return (saved == null || saved.isEmpty) ? 'USD' : saved;
});

final templatesProvider = FutureProvider<List<ServiceTemplate>>((ref) async {
  return parseTemplates(await rootBundle.loadString(kTemplatesAsset));
});

class SubscriptionFilterController extends Notifier<SubscriptionFilter> {
  @override
  SubscriptionFilter build() => SubscriptionFilter.all;

  void select(SubscriptionFilter filter) => state = filter;
}

final subscriptionFilterProvider =
    NotifierProvider<SubscriptionFilterController, SubscriptionFilter>(
  SubscriptionFilterController.new,
);

class SearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

final subscriptionSearchProvider =
    NotifierProvider<SearchQueryController, String>(SearchQueryController.new);

final visibleSubscriptionsProvider =
    Provider<AsyncValue<List<Subscription>>>((ref) {
  final all = ref.watch(subscriptionsProvider);
  final filter = ref.watch(subscriptionFilterProvider);
  final query = ref.watch(subscriptionSearchProvider);
  return all.whenData(
    (list) => filterSubscriptions(list, filter: filter, query: query),
  );
});

/// Monthly total for the Home screen. Loading/error while any input is.
final monthlySummaryProvider = Provider<AsyncValue<MonthlySummary>>((ref) {
  final subs = ref.watch(subscriptionsProvider);
  final rates = ref.watch(exchangeRatesProvider);
  final base = ref.watch(baseCurrencyProvider);

  for (final value in <AsyncValue<Object?>>[subs, rates, base]) {
    if (value.hasError) {
      return AsyncValue<MonthlySummary>.error(
        value.error!,
        value.stackTrace ?? StackTrace.empty,
      );
    }
  }
  final list = subs.valueOrNull;
  final rateMap = rates.valueOrNull;
  final currency = base.valueOrNull;
  if (list == null || rateMap == null || currency == null) {
    return const AsyncValue<MonthlySummary>.loading();
  }
  return AsyncValue.data(
    computeMonthlySummary(
      subscriptions: list,
      converter: CurrencyConverter(rateMap),
      baseCurrency: currency,
    ),
  );
});
