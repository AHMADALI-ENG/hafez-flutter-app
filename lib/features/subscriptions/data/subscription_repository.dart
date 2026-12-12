import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/utils/iso_date.dart';
import '../domain/renewal_calculator.dart';
import '../domain/subscription_input.dart';

/// Everything the UI may do with subscriptions. Screens depend on this
/// interface, so widget tests can use a simple fake instead of a database.
abstract interface class SubscriptionRepository {
  Stream<List<Subscription>> watchAll();
  Stream<Subscription?> watchById(String id);
  Future<Subscription?> getById(String id);

  Future<String> create(SubscriptionInput input);
  Future<void> update(String id, SubscriptionInput input);

  Future<void> pause(String id);

  /// Makes a paused or cancelled subscription active again.
  Future<void> resume(String id);
  Future<void> cancel(String id);

  /// Soft delete: the row stays (with deletedAt) so sync can propagate it.
  Future<void> softDelete(String id);

  /// Moves the renewal date of every active subscription that is in the past
  /// to its next future date. Returns how many were updated.
  Future<int> refreshRenewalDates();
}

/// Drift implementation. Rules enforced here for every write:
///  - updatedAt is refreshed and version incremented (sync conflict handling);
///  - deleted rows are invisible to every read.
class DriftSubscriptionRepository implements SubscriptionRepository {
  DriftSubscriptionRepository(this._db, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  DateTime get _today => RenewalCalculator.dateOnly(_now());

  Expression<bool> _isLive(Subscriptions t) => t.deletedAt.isNull();

  @override
  Stream<List<Subscription>> watchAll() {
    return (_db.select(_db.subscriptions)
          ..where(_isLive)
          ..orderBy([(t) => OrderingTerm.asc(t.nextRenewalDate)]))
        .watch();
  }

  @override
  Stream<Subscription?> watchById(String id) {
    return (_db.select(_db.subscriptions)
          ..where((t) => _isLive(t) & t.id.equals(id)))
        .watchSingleOrNull();
  }

  @override
  Future<Subscription?> getById(String id) {
    return (_db.select(_db.subscriptions)
          ..where((t) => _isLive(t) & t.id.equals(id)))
        .getSingleOrNull();
  }

  @override
  Future<String> create(SubscriptionInput input) async {
    final id = newId();
    final next = RenewalCalculator.nextRenewal(
      start: input.startDate,
      cycle: input.billingCycle,
      today: _today,
    );
    await _db.into(_db.subscriptions).insert(
          SubscriptionsCompanion.insert(
            id: Value(id),
            serviceName: input.serviceName.trim(),
            templateKey: Value(input.templateKey),
            categoryId: input.categoryId,
            amountMinor: input.amountMinor,
            currencyCode: input.currencyCode,
            billingCycle: input.billingCycle,
            startDate: toIsoDate(RenewalCalculator.dateOnly(input.startDate)),
            nextRenewalDate: toIsoDate(next),
            paymentMethodLabel: Value(_blankToNull(input.paymentMethodLabel)),
            cardLast4: Value(_blankToNull(input.cardLast4)),
            reminderLeadDays: Value(input.reminderLeadDays),
            notes: Value(_blankToNull(input.notes)),
          ),
        );
    return id;
  }

  @override
  Future<void> update(String id, SubscriptionInput input) {
    return _mutate(id, (current) {
      final next = RenewalCalculator.nextRenewal(
        start: input.startDate,
        cycle: input.billingCycle,
        today: _today,
      );
      return SubscriptionsCompanion(
        serviceName: Value(input.serviceName.trim()),
        templateKey: Value(input.templateKey ?? current.templateKey),
        categoryId: Value(input.categoryId),
        amountMinor: Value(input.amountMinor),
        currencyCode: Value(input.currencyCode),
        billingCycle: Value(input.billingCycle),
        startDate: Value(toIsoDate(RenewalCalculator.dateOnly(input.startDate))),
        nextRenewalDate: Value(toIsoDate(next)),
        paymentMethodLabel: Value(_blankToNull(input.paymentMethodLabel)),
        cardLast4: Value(_blankToNull(input.cardLast4)),
        reminderLeadDays: Value(input.reminderLeadDays),
        notes: Value(_blankToNull(input.notes)),
      );
    });
  }

  @override
  Future<void> pause(String id) {
    return _mutate(
      id,
      (_) => SubscriptionsCompanion(
        status: const Value(SubscriptionStatus.paused),
        pausedAt: Value(_now().toUtc()),
      ),
    );
  }

  @override
  Future<void> resume(String id) {
    return _mutate(id, (current) {
      final next = RenewalCalculator.nextRenewal(
        start: parseIsoDate(current.startDate),
        cycle: current.billingCycle,
        today: _today,
      );
      return SubscriptionsCompanion(
        status: const Value(SubscriptionStatus.active),
        pausedAt: const Value(null),
        cancelledAt: const Value(null),
        nextRenewalDate: Value(toIsoDate(next)),
      );
    });
  }

  @override
  Future<void> cancel(String id) {
    return _mutate(
      id,
      (_) => SubscriptionsCompanion(
        status: const Value(SubscriptionStatus.cancelled),
        cancelledAt: Value(_now().toUtc()),
      ),
    );
  }

  @override
  Future<void> softDelete(String id) {
    return _mutate(
      id,
      (_) => SubscriptionsCompanion(deletedAt: Value(_now().toUtc())),
    );
  }

  @override
  Future<int> refreshRenewalDates() {
    return _db.transaction(() async {
      final todayIso = toIsoDate(_today);
      final stale = await (_db.select(_db.subscriptions)
            ..where(
              (t) =>
                  _isLive(t) &
                  t.status.equalsValue(SubscriptionStatus.active) &
                  t.nextRenewalDate.isSmallerThanValue(todayIso),
            ))
          .get();
      for (final s in stale) {
        final next = RenewalCalculator.nextRenewal(
          start: parseIsoDate(s.startDate),
          cycle: s.billingCycle,
          today: _today,
        );
        await _write(
          s,
          SubscriptionsCompanion(nextRenewalDate: Value(toIsoDate(next))),
        );
      }
      return stale.length;
    });
  }

  /// Reads the live row, builds the change, and writes it with updatedAt and
  /// version bumped, all in one transaction. A missing row is a no-op.
  Future<void> _mutate(
    String id,
    SubscriptionsCompanion Function(Subscription current) build,
  ) {
    return _db.transaction(() async {
      final current = await getById(id);
      if (current == null) return;
      await _write(current, build(current));
    });
  }

  Future<void> _write(Subscription current, SubscriptionsCompanion changes) {
    return (_db.update(_db.subscriptions)
          ..where((t) => t.id.equals(current.id)))
        .write(
      changes.copyWith(
        updatedAt: Value(_now().toUtc()),
        version: Value(current.version + 1),
      ),
    );
  }

  static String? _blankToNull(String? value) {
    final text = value?.trim();
    return (text == null || text.isEmpty) ? null : text;
  }
}
