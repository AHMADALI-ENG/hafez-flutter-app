import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'currency_converter.dart';

class ExchangeRateRepository {
  ExchangeRateRepository(this._db);

  final AppDatabase _db;

  /// currency code -> USD per 1 unit x 1,000,000.
  Stream<Map<String, int>> watchRates() {
    return _db.select(_db.exchangeRates).watch().map(
          (rows) => <String, int>{
            for (final r in rows) r.currencyCode: r.rateScaled,
          },
        );
  }

  Future<void> upsertRate(String currency, int usdPerUnitScaled) {
    return _db.into(_db.exchangeRates).insertOnConflictUpdate(
          ExchangeRatesCompanion.insert(
            currencyCode: currency,
            rateScaled: usdPerUnitScaled,
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  /// Adds the default rates that are missing. Never overwrites a rate the user
  /// has set, so it is safe to run on every start.
  Future<void> ensureDefaults() async {
    final existing = await _db.select(_db.exchangeRates).get();
    final have = <String>{for (final r in existing) r.currencyCode};
    for (final entry in DefaultRates.usdPerUnitScaled.entries) {
      if (!have.contains(entry.key)) {
        await upsertRate(entry.key, entry.value);
      }
    }
  }
}
