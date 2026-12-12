import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hafiz/core/database/app_database.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/core/settings/settings_repository.dart';
import 'package:hafiz/features/subscriptions/data/subscription_repository.dart';
import 'package:hafiz/features/subscriptions/domain/service_template.dart';
import 'package:hafiz/features/subscriptions/domain/subscription_input.dart';
import 'package:hafiz/features/subscriptions/presentation/subscription_providers.dart';

import 'fakes.dart';

Subscription makeSubscription({
  String id = 's1',
  String name = 'Netflix',
  int amountMinor = 1599,
  String currency = 'USD',
  BillingCycle cycle = BillingCycle.monthly,
  SubscriptionStatus status = SubscriptionStatus.active,
  String start = '2026-01-15',
  String next = '2026-02-15',
  String category = 'cat_entertainment',
  DateTime? deletedAt,
}) {
  return Subscription(
    id: id,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    deletedAt: deletedAt,
    version: 1,
    serviceName: name,
    templateKey: null,
    categoryId: category,
    amountMinor: amountMinor,
    currencyCode: currency,
    billingCycle: cycle,
    status: status,
    startDate: start,
    nextRenewalDate: next,
    pausedAt: null,
    cancelledAt: null,
    paymentMethodLabel: null,
    cardLast4: null,
    reminderLeadDays: null,
    notes: null,
  );
}

Category makeCategory(String id, String name, int order) {
  return Category(
    id: id,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    deletedAt: null,
    version: 1,
    name: name,
    iconKey: 'category',
    colorHex: '#0A5C43',
    sortOrder: order,
    isSystem: true,
  );
}

final List<Category> defaultCategories = <Category>[
  makeCategory('cat_entertainment', 'Entertainment & Media', 0),
  makeCategory('cat_productivity', 'Productivity & Software', 1),
  makeCategory('cat_other', 'Other', 5),
];

/// In-memory stand-in for the database repository (widget tests).
class FakeSubscriptionRepository implements SubscriptionRepository {
  FakeSubscriptionRepository([List<Subscription> initial = const []])
      : items = List<Subscription>.of(initial);

  final List<Subscription> items;
  final List<String> calls = <String>[];
  final List<SubscriptionInput> created = <SubscriptionInput>[];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<Subscription> get _live =>
      items.where((s) => s.deletedAt == null).toList();

  void _replace(String id, Subscription Function(Subscription) change) {
    final index = items.indexWhere((s) => s.id == id);
    if (index >= 0) items[index] = change(items[index]);
    _changes.add(null);
  }

  @override
  Stream<List<Subscription>> watchAll() async* {
    yield _live;
    await for (final _ in _changes.stream) {
      yield _live;
    }
  }

  @override
  Stream<Subscription?> watchById(String id) async* {
    yield await getById(id);
    await for (final _ in _changes.stream) {
      yield await getById(id);
    }
  }

  @override
  Future<Subscription?> getById(String id) async {
    for (final s in _live) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<String> create(SubscriptionInput input) async {
    created.add(input);
    calls.add('create');
    final id = 'new-${created.length}';
    items.add(
      makeSubscription(
        id: id,
        name: input.serviceName,
        amountMinor: input.amountMinor,
        currency: input.currencyCode,
        cycle: input.billingCycle,
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> update(String id, SubscriptionInput input) async {
    calls.add('update:$id');
    _replace(id, (s) => s.copyWith(serviceName: input.serviceName));
  }

  @override
  Future<void> pause(String id) async {
    calls.add('pause:$id');
    _replace(id, (s) => s.copyWith(status: SubscriptionStatus.paused));
  }

  @override
  Future<void> resume(String id) async {
    calls.add('resume:$id');
    _replace(id, (s) => s.copyWith(status: SubscriptionStatus.active));
  }

  @override
  Future<void> cancel(String id) async {
    calls.add('cancel:$id');
    _replace(id, (s) => s.copyWith(status: SubscriptionStatus.cancelled));
  }

  @override
  Future<void> softDelete(String id) async {
    calls.add('delete:$id');
    _replace(id, (s) => s.copyWith(deletedAt: Value(DateTime.utc(2026, 3))));
  }

  @override
  Future<int> refreshRenewalDates() async => 0;
}

/// Providers wired to in-memory data, so screens run without a database.
List<Override> dataOverrides({
  FakeSubscriptionRepository? repository,
  List<Category>? categories,
  Map<String, int> rates = const <String, int>{},
  String baseCurrency = 'USD',
  FakeSettingsRepository? settings,
}) {
  final json = File('assets/templates/services.json').readAsStringSync();
  return <Override>[
    subscriptionRepositoryProvider
        .overrideWithValue(repository ?? FakeSubscriptionRepository()),
    categoriesProvider.overrideWith(
      (ref) => Stream<List<Category>>.value(categories ?? defaultCategories),
    ),
    exchangeRatesProvider
        .overrideWith((ref) => Stream<Map<String, int>>.value(rates)),
    baseCurrencyProvider.overrideWith((ref) async => baseCurrency),
    templatesProvider.overrideWith((ref) async => parseTemplates(json)),
    settingsRepositoryProvider
        .overrideWithValue(settings ?? FakeSettingsRepository()),
  ];
}
