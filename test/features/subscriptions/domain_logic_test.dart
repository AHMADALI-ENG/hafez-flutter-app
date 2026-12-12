import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/core/fx/currency_converter.dart';
import 'package:hafiz/features/subscriptions/domain/monthly_summary.dart';
import 'package:hafiz/features/subscriptions/domain/service_template.dart';
import 'package:hafiz/features/subscriptions/domain/subscription_filter.dart';
import 'package:hafiz/features/subscriptions/domain/subscription_validator.dart';

import '../../helpers/data_fakes.dart';

void main() {
  group('SubscriptionValidator', () {
    test('name', () {
      expect(SubscriptionValidator.name(null), FieldError.required);
      expect(SubscriptionValidator.name('   '), FieldError.required);
      expect(SubscriptionValidator.name('Netflix'), isNull);
      expect(SubscriptionValidator.name('x' * 81), FieldError.tooLong);
      expect(SubscriptionValidator.name('x' * 80), isNull);
    });

    test('amount', () {
      expect(SubscriptionValidator.amount('', 'USD'), FieldError.required);
      expect(SubscriptionValidator.amount('abc', 'USD'), FieldError.invalidAmount);
      expect(SubscriptionValidator.amount('-5', 'USD'), FieldError.invalidAmount);
      expect(SubscriptionValidator.amount('0', 'USD'), FieldError.mustBePositive);
      expect(SubscriptionValidator.amount('0.00', 'USD'), FieldError.mustBePositive);
      expect(SubscriptionValidator.amount('1.999', 'USD'), FieldError.tooManyDecimals);
      expect(SubscriptionValidator.amount('15.99', 'USD'), isNull);
      expect(SubscriptionValidator.amount('15,99', 'EUR'), isNull);
      expect(SubscriptionValidator.amount('٢٥٠٠٠', 'SYP'), isNull);
      expect(SubscriptionValidator.amount('1234567890', 'USD'), FieldError.invalidAmount);
    });

    test('card last 4 is optional but strict', () {
      expect(SubscriptionValidator.cardLast4(null), isNull);
      expect(SubscriptionValidator.cardLast4(''), isNull);
      expect(SubscriptionValidator.cardLast4('4821'), isNull);
      expect(SubscriptionValidator.cardLast4('482'), FieldError.invalidLast4);
      expect(SubscriptionValidator.cardLast4('48211'), FieldError.invalidLast4);
      expect(SubscriptionValidator.cardLast4('48a1'), FieldError.invalidLast4);
      // A full card number must never get through.
      expect(
        SubscriptionValidator.cardLast4('4111111111111111'),
        FieldError.invalidLast4,
      );
    });

    test('payment label and notes lengths', () {
      expect(SubscriptionValidator.paymentLabel('Visa'), isNull);
      expect(SubscriptionValidator.paymentLabel('x' * 41), FieldError.tooLong);
      expect(SubscriptionValidator.notes('x' * 500), isNull);
      expect(SubscriptionValidator.notes('x' * 501), FieldError.tooLong);
    });
  });

  group('filterSubscriptions', () {
    final subs = [
      makeSubscription(id: 'a', name: 'Spotify', next: '2026-03-20'),
      makeSubscription(id: 'b', name: 'Netflix', next: '2026-03-05'),
      makeSubscription(
        id: 'c',
        name: 'Gym',
        status: SubscriptionStatus.paused,
        next: '2026-03-01',
      ),
      makeSubscription(
        id: 'd',
        name: 'Old VPN',
        status: SubscriptionStatus.cancelled,
        next: '2026-02-01',
      ),
      makeSubscription(id: 'e', name: 'Deleted', deletedAt: DateTime.utc(2026)),
    ];

    List<String> ids(SubscriptionFilter f, [String q = '']) =>
        filterSubscriptions(subs, filter: f, query: q)
            .map((s) => s.id)
            .toList();

    test('all: deleted hidden, active first by date, then paused, cancelled', () {
      expect(ids(SubscriptionFilter.all), ['b', 'a', 'c', 'd']);
    });

    test('by status', () {
      expect(ids(SubscriptionFilter.active), ['b', 'a']);
      expect(ids(SubscriptionFilter.paused), ['c']);
      expect(ids(SubscriptionFilter.cancelled), ['d']);
      expect(ids(SubscriptionFilter.expired), isEmpty);
    });

    test('search is case-insensitive and trimmed', () {
      expect(ids(SubscriptionFilter.all, '  NET '), ['b']);
      expect(ids(SubscriptionFilter.active, 'o'), ['a']); // Spotify only
      expect(ids(SubscriptionFilter.all, 'zzz'), isEmpty);
    });
  });

  group('computeMonthlySummary', () {
    const converter = CurrencyConverter(DefaultRates.usdPerUnitScaled);

    test('counts only active subscriptions, normalised to months', () {
      final summary = computeMonthlySummary(
        subscriptions: [
          makeSubscription(id: '1', amountMinor: 1599),
          makeSubscription(
            id: '2',
            amountMinor: 12000,
            cycle: BillingCycle.yearly,
          ),
          makeSubscription(
            id: '3',
            amountMinor: 5000,
            status: SubscriptionStatus.paused,
          ),
          makeSubscription(
            id: '4',
            amountMinor: 5000,
            status: SubscriptionStatus.cancelled,
          ),
          makeSubscription(id: '5', amountMinor: 5000, deletedAt: DateTime.utc(2026)),
        ],
        converter: converter,
        baseCurrency: 'USD',
      );
      expect(summary.totalMinor, 2599); // 15.99 + 120/12
      expect(summary.includedCount, 2);
      expect(summary.excludedCount, 0);
      expect(summary.currency, 'USD');
    });

    test('converts other currencies with the manual rates', () {
      final summary = computeMonthlySummary(
        subscriptions: [
          makeSubscription(id: '1', amountMinor: 37500, currency: 'SAR'),
          makeSubscription(id: '2', amountMinor: 1350000, currency: 'SYP'),
        ],
        converter: converter,
        baseCurrency: 'USD',
      );
      expect(summary.totalMinor, closeTo(20000, 6)); // ~100 + ~100 USD
      expect(summary.includedCount, 2);
    });

    test('subscriptions without an exchange rate are reported, not guessed', () {
      final summary = computeMonthlySummary(
        subscriptions: [
          makeSubscription(id: '1', amountMinor: 1000),
          makeSubscription(id: '2', amountMinor: 999, currency: 'EUR'),
        ],
        converter: converter,
        baseCurrency: 'USD',
      );
      expect(summary.totalMinor, 1000);
      expect(summary.includedCount, 1);
      expect(summary.excludedCount, 1);
      expect(summary.activeCount, 2);
    });

    test('no subscriptions gives zero', () {
      final summary = computeMonthlySummary(
        subscriptions: const [],
        converter: converter,
        baseCurrency: 'USD',
      );
      expect(summary.totalMinor, 0);
      expect(summary.activeCount, 0);
    });
  });

  group('parseTemplates', () {
    test('reads valid entries and defaults an unknown cycle to monthly', () {
      final list = parseTemplates('''
{"templates":[
 {"key":"a","name":"A","category":"cat_other","cycle":"yearly"},
 {"key":"b","name":"B","category":"cat_other","cycle":"nonsense"}
]}''');
      expect(list.map((t) => t.key), ['a', 'b']);
      expect(list[0].cycle, BillingCycle.yearly);
      expect(list[1].cycle, BillingCycle.monthly);
    });

    test('skips broken and duplicate entries instead of failing', () {
      final list = parseTemplates('''
{"templates":[
 {"key":"a","name":"A","category":"cat_other"},
 {"key":"a","name":"Again","category":"cat_other"},
 {"key":"","name":"NoKey","category":"cat_other"},
 {"key":"c","name":"  ","category":"cat_other"},
 {"key":"d","name":"D"},
 "not a map",
 {"key":"e","name":"E","category":"cat_other"}
]}''');
      expect(list.map((t) => t.key), ['a', 'e']);
    });

    test('bad JSON gives an empty catalog', () {
      expect(parseTemplates('not json'), isEmpty);
      expect(parseTemplates('[]'), isEmpty);
      expect(parseTemplates('{"templates": 5}'), isEmpty);
    });
  });

  group('bundled services.json', () {
    final list = parseTemplates(
      File('assets/templates/services.json').readAsStringSync(),
    );

    test('is substantial and has unique keys and names', () {
      expect(list.length, greaterThanOrEqualTo(30));
      expect(list.map((t) => t.key).toSet().length, list.length);
      expect(list.map((t) => t.name.toLowerCase()).toSet().length, list.length);
    });

    test('only uses seeded categories', () {
      const seeded = {
        'cat_entertainment',
        'cat_productivity',
        'cat_cloud',
        'cat_health',
        'cat_utilities',
        'cat_other',
      };
      for (final t in list) {
        expect(seeded, contains(t.categoryId), reason: t.key);
      }
    });
  });
}
