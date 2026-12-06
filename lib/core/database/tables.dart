// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Client-generated UUID v4. Rows can be created offline and merged on sync
/// without ID collisions.
String newId() => _uuid.v4();

DateTime nowUtc() => DateTime.now().toUtc();

// ---------------------------------------------------------------------------
// Enums (stored as text, so values stay readable and migration-safe)
// ---------------------------------------------------------------------------
enum BillingCycle { weekly, monthly, quarterly, yearly }

enum SubscriptionStatus { active, paused, cancelled, expired }

enum PaymentStatus { scheduled, paid, skipped }

enum BudgetScope { overall, category }

enum AppNotificationType {
  renewalReminder,
  budgetWarning,
  budgetExceeded,
  paymentRecorded,
  subscriptionPaused,
  subscriptionCancelled,
}

// ---------------------------------------------------------------------------
// Sync-ready columns shared by every user-data table.
//  - id: UUID (primary key, declared per table below)
//  - updatedAt + version: conflict resolution (last-write-wins, version as tiebreaker)
//  - deletedAt: soft delete, so deletions can propagate to the server
// RULE: repositories must bump updatedAt and version on every write.
// ---------------------------------------------------------------------------
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
}

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------
class Categories extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get iconKey => text().withDefault(const Constant('category'))();
  TextColumn get colorHex => text().withDefault(const Constant('#0A5C43'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Subscriptions
// Money: integer minor units (cents). Dates: ISO 'YYYY-MM-DD' text, because a
// renewal is a calendar date, not an instant - avoids timezone/DST shifts.
// ---------------------------------------------------------------------------
@TableIndex(name: 'idx_subs_status_renewal', columns: {#status, #nextRenewalDate})
@TableIndex(name: 'idx_subs_category', columns: {#categoryId})
class Subscriptions extends Table with SyncColumns {
  TextColumn get serviceName => text().withLength(min: 1, max: 80)();
  TextColumn get templateKey => text().nullable()(); // e.g. 'netflix'
  TextColumn get categoryId => text().references(Categories, #id)();

  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerOrEqualValue(0))();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  TextColumn get billingCycle => textEnum<BillingCycle>()();
  TextColumn get status =>
      textEnum<SubscriptionStatus>().withDefault(const Constant('active'))();

  TextColumn get startDate => text().withLength(min: 10, max: 10)();
  TextColumn get nextRenewalDate => text().withLength(min: 10, max: 10)();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();

  // SECURITY: never a full card number. Free-text label + optional last 4.
  TextColumn get paymentMethodLabel => text().withLength(max: 40).nullable()();
  TextColumn get cardLast4 => text().withLength(min: 4, max: 4).nullable()();

  /// null = no reminder. Design offers 1 / 3 / 7 days.
  IntColumn get reminderLeadDays =>
      integer().nullable().check(reminderLeadDays.isBetweenValues(1, 60))();
  TextColumn get notes => text().withLength(max: 500).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Payments (history). Powers "Total Paid (12 mo)", daily details, reports.
// Amount/currency are copied from the subscription at the time, so later price
// changes don't rewrite history.
// ---------------------------------------------------------------------------
@TableIndex(name: 'idx_payments_due', columns: {#dueDate})
class Payments extends Table with SyncColumns {
  TextColumn get subscriptionId => text().references(Subscriptions, #id)();
  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerOrEqualValue(0))();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  TextColumn get dueDate => text().withLength(min: 10, max: 10)();
  DateTimeColumn get paidAt => dateTime().nullable()();
  TextColumn get status =>
      textEnum<PaymentStatus>().withDefault(const Constant('scheduled'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {subscriptionId, dueDate},
      ];
}

// ---------------------------------------------------------------------------
// Budgets: one 'overall' row + optional per-category caps (in base currency).
// scopeKey = 'overall' | 'cat:<categoryId>' guarantees uniqueness (SQLite
// treats NULLs as distinct, so a unique index on categoryId alone isn't enough).
// ---------------------------------------------------------------------------
class Budgets extends Table with SyncColumns {
  TextColumn get scopeKey => text().unique()();
  TextColumn get scope => textEnum<BudgetScope>()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  IntColumn get monthlyLimitMinor =>
      integer().check(monthlyLimitMinor.isBiggerThanValue(0))();
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  IntColumn get warningThresholdPercent => integer()
      .withDefault(const Constant(85))
      .check(warningThresholdPercent.isBetweenValues(1, 100))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Manual exchange rates. rateScaled = (base units per 1 unit of currency)
// x 1,000,000, stored as an integer to avoid floating point.
// ---------------------------------------------------------------------------
class ExchangeRates extends Table {
  TextColumn get currencyCode => text().withLength(min: 3, max: 3)();
  IntColumn get rateScaled =>
      integer().check(rateScaled.isBiggerThanValue(0))();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();

  @override
  Set<Column> get primaryKey => {currencyCode};
}

// ---------------------------------------------------------------------------
// In-app notification center (local only; not synced).
// dedupeKey stops the scheduler from creating the same reminder twice,
// e.g. 'renewal:<subId>:2026-12-05:3'.
// ---------------------------------------------------------------------------
@TableIndex(name: 'idx_notif_created', columns: {#createdAt})
class AppNotifications extends Table {
  TextColumn get id => text().clientDefault(newId)();
  TextColumn get type => textEnum<AppNotificationType>()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get body => text().withLength(max: 400)();
  TextColumn get subscriptionId => text()
      .nullable()
      .references(Subscriptions, #id, onDelete: KeyAction.setNull)();
  TextColumn get dedupeKey => text().nullable().unique()();
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Key/value app settings (theme, language, base currency, lead time, ...).
// ---------------------------------------------------------------------------
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get query => text().withLength(min: 1, max: 80).unique()();
  DateTimeColumn get searchedAt => dateTime().clientDefault(nowUtc)();
}
