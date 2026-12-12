import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/database/app_database.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/core/fx/currency_converter.dart';
import 'package:hafiz/core/fx/exchange_rate_repository.dart';
import 'package:hafiz/features/subscriptions/data/category_repository.dart';
import 'package:hafiz/features/subscriptions/data/subscription_repository.dart';
import 'package:hafiz/features/subscriptions/domain/subscription_input.dart';
import 'package:sqlite3/sqlite3.dart';

bool _sqliteAvailable() {
  try {
    sqlite3.openInMemory().dispose();
    return true;
  } catch (_) {
    return false;
  }
}

SubscriptionInput _input({
  String name = 'Netflix',
  DateTime? start,
  BillingCycle cycle = BillingCycle.monthly,
  String? label,
  String? last4,
  String? notes,
}) {
  return SubscriptionInput(
    serviceName: name,
    categoryId: 'cat_entertainment',
    amountMinor: 1599,
    currencyCode: 'USD',
    billingCycle: cycle,
    startDate: start ?? DateTime(2026, 1, 31),
    paymentMethodLabel: label,
    cardLast4: last4,
    notes: notes,
  );
}

void main() {
  final available = _sqliteAvailable();

  group(
    'DriftSubscriptionRepository (in-memory)',
    () {
      late AppDatabase db;
      late DateTime now;
      late DriftSubscriptionRepository repo;

      setUp(() {
        db = AppDatabase(NativeDatabase.memory());
        now = DateTime(2026, 3, 10, 14, 30);
        repo = DriftSubscriptionRepository(db, now: () => now);
      });
      tearDown(() => db.close());

      test('create stores a trimmed record with the next renewal date', () async {
        final id = await repo.create(_input(name: '  Netflix  '));
        final s = (await repo.getById(id))!;
        expect(s.serviceName, 'Netflix');
        expect(s.startDate, '2026-01-31');
        // Today is Mar 10: Jan 31 and Feb 28 are past, so Mar 31.
        expect(s.nextRenewalDate, '2026-03-31');
        expect(s.status, SubscriptionStatus.active);
        expect(s.version, 1);
      });

      test('a future start date stays as the next renewal', () async {
        final id = await repo.create(_input(start: DateTime(2026, 6, 1)));
        expect((await repo.getById(id))!.nextRenewalDate, '2026-06-01');
      });

      test('blank optional fields are stored as null', () async {
        final id = await repo.create(_input(label: '  ', last4: '', notes: ' '));
        final s = (await repo.getById(id))!;
        expect(s.paymentMethodLabel, isNull);
        expect(s.cardLast4, isNull);
        expect(s.notes, isNull);
      });

      test('update bumps version and updatedAt and recalculates the date',
          () async {
        final id = await repo.create(_input());
        now = DateTime(2026, 3, 11);
        await repo.update(id, _input(name: 'Netflix 4K', cycle: BillingCycle.yearly));
        final s = (await repo.getById(id))!;
        expect(s.serviceName, 'Netflix 4K');
        expect(s.billingCycle, BillingCycle.yearly);
        expect(s.nextRenewalDate, '2027-01-31');
        expect(s.version, 2);
        expect(s.updatedAt.toUtc(), DateTime(2026, 3, 11).toUtc());
      });

      test('pause, resume and cancel change status and bump the version',
          () async {
        final id = await repo.create(_input());

        await repo.pause(id);
        var s = (await repo.getById(id))!;
        expect(s.status, SubscriptionStatus.paused);
        expect(s.pausedAt, isNotNull);
        expect(s.version, 2);

        now = DateTime(2026, 5, 2);
        await repo.resume(id);
        s = (await repo.getById(id))!;
        expect(s.status, SubscriptionStatus.active);
        expect(s.pausedAt, isNull);
        expect(s.nextRenewalDate, '2026-05-31'); // recomputed from today
        expect(s.version, 3);

        await repo.cancel(id);
        s = (await repo.getById(id))!;
        expect(s.status, SubscriptionStatus.cancelled);
        expect(s.cancelledAt, isNotNull);

        await repo.resume(id); // reactivate
        s = (await repo.getById(id))!;
        expect(s.status, SubscriptionStatus.active);
        expect(s.cancelledAt, isNull);
      });

      test('soft delete hides the row from every read but keeps it', () async {
        final id = await repo.create(_input());
        await repo.softDelete(id);

        expect(await repo.getById(id), isNull);
        expect(await repo.watchAll().first, isEmpty);
        expect(await repo.watchById(id).first, isNull);

        final raw = await db.select(db.subscriptions).get();
        expect(raw.single.deletedAt, isNotNull);
        expect(raw.single.version, 2);
      });

      test('actions on a missing id do nothing and do not throw', () async {
        await repo.pause('nope');
        await repo.resume('nope');
        await repo.cancel('nope');
        await repo.softDelete('nope');
        await repo.update('nope', _input());
        expect(await db.select(db.subscriptions).get(), isEmpty);
      });

      test('watchAll is ordered by next renewal date', () async {
        await repo.create(_input(name: 'Late', start: DateTime(2026, 9, 1)));
        await repo.create(_input(name: 'Soon', start: DateTime(2026, 4, 1)));
        final names = (await repo.watchAll().first).map((s) => s.serviceName);
        expect(names, ['Soon', 'Late']);
      });

      test('refreshRenewalDates rolls only stale active subscriptions forward',
          () async {
        final activeId = await repo.create(_input());
        final pausedId = await repo.create(_input(name: 'Paused one'));
        await repo.pause(pausedId);

        // Make both look stale, as if the app had not run for months.
        await db.customStatement(
          "UPDATE subscriptions SET next_renewal_date = '2025-12-31'",
        );

        final updated = await repo.refreshRenewalDates();
        expect(updated, 1);
        expect((await repo.getById(activeId))!.nextRenewalDate, '2026-03-31');
        expect((await repo.getById(pausedId))!.nextRenewalDate, '2025-12-31');
        expect((await repo.getById(activeId))!.version, 2);

        expect(await repo.refreshRenewalDates(), 0); // idempotent
      });

      test('seeded categories are readable in order', () async {
        final categories =
            await DriftCategoryRepository(db).watchAll().first;
        expect(categories.length, 6);
        expect(categories.first.id, 'cat_entertainment');
      });
    },
    skip: available ? false : 'native sqlite3 library not found on this machine',
  );

  group(
    'ExchangeRateRepository (in-memory)',
    () {
      late AppDatabase db;
      late ExchangeRateRepository repo;

      setUp(() {
        db = AppDatabase(NativeDatabase.memory());
        repo = ExchangeRateRepository(db);
      });
      tearDown(() => db.close());

      test('ensureDefaults adds the default rates', () async {
        await repo.ensureDefaults();
        final rates = await repo.watchRates().first;
        expect(rates, DefaultRates.usdPerUnitScaled);
      });

      test('ensureDefaults never overwrites a rate the user set', () async {
        await repo.upsertRate('SYP', 8000);
        await repo.ensureDefaults();
        final rates = await repo.watchRates().first;
        expect(rates['SYP'], 8000);
        expect(rates['SAR'], DefaultRates.usdPerUnitScaled['SAR']);
      });

      test('running ensureDefaults twice is harmless', () async {
        await repo.ensureDefaults();
        await repo.ensureDefaults();
        expect((await repo.watchRates().first).length, 3);
      });
    },
    skip: available ? false : 'native sqlite3 library not found on this machine',
  );
}
