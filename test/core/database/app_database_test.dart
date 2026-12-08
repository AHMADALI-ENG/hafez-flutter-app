import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/database/app_database.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/core/settings/settings_repository.dart';
import 'package:sqlite3/sqlite3.dart';

/// These tests need a native SQLite library. CI installs libsqlite3; on a dev
/// machine without it they are skipped (with a reason) instead of failing.
bool _sqliteAvailable() {
  try {
    sqlite3.openInMemory().dispose();
    return true;
  } catch (_) {
    return false;
  }
}

SubscriptionsCompanion _sub({
  String id = 'sub_1',
  String categoryId = 'cat_entertainment',
  int amountMinor = 1599,
}) {
  return SubscriptionsCompanion.insert(
    id: Value(id),
    serviceName: 'Netflix',
    categoryId: categoryId,
    amountMinor: amountMinor,
    currencyCode: 'USD',
    billingCycle: BillingCycle.monthly,
    startDate: '2026-01-15',
    nextRenewalDate: '2026-02-15',
  );
}

void main() {
  final available = _sqliteAvailable();

  group(
    'AppDatabase (in-memory)',
    () {
      late AppDatabase db;

      setUp(() => db = AppDatabase(NativeDatabase.memory()));
      tearDown(() => db.close());

      test('seeds the six default categories with stable ids', () async {
        final rows = await db.select(db.categories).get();
        expect(rows.length, 6);
        expect(
          rows.map((c) => c.id),
          containsAll(<String>[
            'cat_entertainment',
            'cat_productivity',
            'cat_cloud',
            'cat_health',
            'cat_utilities',
            'cat_other',
          ]),
        );
        expect(rows.every((c) => c.isSystem), isTrue);
      });

      test('seeds default settings', () async {
        final settings = SettingsRepository(db);
        expect(await settings.get(SettingKeys.baseCurrency), 'USD');
        expect(await settings.get(SettingKeys.defaultLeadDays), '3');
        expect(await settings.get(SettingKeys.themeMode), 'light');
        expect(await settings.get('missing_key'), isNull);
      });

      test('settings set() overwrites an existing value', () async {
        final settings = SettingsRepository(db);
        await settings.set(SettingKeys.themeMode, ThemeMode.dark.name);
        expect(await settings.get(SettingKeys.themeMode), 'dark');
        expect(parseThemeMode('dark'), ThemeMode.dark);
        expect(parseThemeMode('nonsense'), ThemeMode.light);
        expect(parseThemeMode(null), ThemeMode.light);
      });

      test('new rows get sync defaults (version 1, not deleted)', () async {
        await db.into(db.subscriptions).insert(_sub());
        final row = await (db.select(db.subscriptions)
              ..where((t) => t.id.equals('sub_1')))
            .getSingle();
        expect(row.version, 1);
        expect(row.deletedAt, isNull);
        expect(row.status, SubscriptionStatus.active);
        expect(
          DateTime.now().difference(row.createdAt).inSeconds.abs(),
          lessThan(60),
        );
      });

      test('generates a UUID when no id is supplied', () async {
        await db.into(db.subscriptions).insert(
              SubscriptionsCompanion.insert(
                serviceName: 'Spotify',
                categoryId: 'cat_entertainment',
                amountMinor: 999,
                currencyCode: 'USD',
                billingCycle: BillingCycle.monthly,
                startDate: '2026-01-01',
                nextRenewalDate: '2026-02-01',
              ),
            );
        final row = await db.select(db.subscriptions).getSingle();
        expect(
          row.id,
          matches(RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          )),
        );
      });

      test('rejects a subscription with an unknown category (FK on)',
          () async {
        await expectLater(
          db.into(db.subscriptions).insert(_sub(categoryId: 'nope')),
          throwsA(anything),
        );
      });

      test('rejects negative amounts (CHECK constraint)', () async {
        await expectLater(
          db.into(db.subscriptions).insert(_sub(amountMinor: -1)),
          throwsA(anything),
        );
      });

      test('prevents duplicate payments for the same due date', () async {
        await db.into(db.subscriptions).insert(_sub());
        PaymentsCompanion payment() => PaymentsCompanion.insert(
              subscriptionId: 'sub_1',
              amountMinor: 1599,
              currencyCode: 'USD',
              dueDate: '2026-02-15',
            );
        await db.into(db.payments).insert(payment());
        await expectLater(
          db.into(db.payments).insert(payment()),
          throwsA(anything),
        );
      });

      test('allows only one overall budget (scopeKey unique)', () async {
        BudgetsCompanion overall() => BudgetsCompanion.insert(
              scopeKey: 'overall',
              scope: BudgetScope.overall,
              monthlyLimitMinor: 50000,
              currencyCode: 'USD',
            );
        await db.into(db.budgets).insert(overall());
        await expectLater(db.into(db.budgets).insert(overall()), throwsA(anything));
      });

      test('rejects a zero budget limit', () async {
        await expectLater(
          db.into(db.budgets).insert(
                BudgetsCompanion.insert(
                  scopeKey: 'overall',
                  scope: BudgetScope.overall,
                  monthlyLimitMinor: 0,
                  currencyCode: 'USD',
                ),
              ),
          throwsA(anything),
        );
      });

      test('notification dedupeKey is unique', () async {
        AppNotificationsCompanion note() => AppNotificationsCompanion.insert(
              type: AppNotificationType.renewalReminder,
              title: 'Netflix renews soon',
              body: 'In 3 days',
              dedupeKey: const Value('renewal:sub_1:2026-02-15:3'),
            );
        await db.into(db.appNotifications).insert(note());
        await expectLater(
          db.into(db.appNotifications).insert(note()),
          throwsA(anything),
        );
      });

      test('deleting a subscription keeps its notifications (set null)',
          () async {
        await db.into(db.subscriptions).insert(_sub());
        await db.into(db.appNotifications).insert(
              AppNotificationsCompanion.insert(
                type: AppNotificationType.paymentRecorded,
                title: 'Payment recorded',
                body: 'Netflix',
                subscriptionId: const Value('sub_1'),
              ),
            );
        await (db.delete(db.subscriptions)
              ..where((t) => t.id.equals('sub_1')))
            .go();
        final note = await db.select(db.appNotifications).getSingle();
        expect(note.subscriptionId, isNull);
      });
    },
    skip: available ? false : 'native sqlite3 library not found on this machine',
  );
}
