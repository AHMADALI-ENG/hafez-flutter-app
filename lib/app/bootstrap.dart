import 'dart:io';

import 'package:flutter/material.dart' show ThemeMode;

import '../core/database/app_database.dart';
import '../core/database/connection.dart';
import '../core/fx/exchange_rate_repository.dart';
import '../core/security/db_key_manager.dart';
import '../core/security/secret_store.dart';
import '../core/settings/settings_repository.dart';
import '../features/lock/domain/lock_state.dart';
import '../features/lock/domain/pin_service.dart';
import '../features/subscriptions/data/subscription_repository.dart';

/// A database file exists but its encryption key is gone (app data restored
/// without the Keystore, or the Keystore was reset). The data cannot be read.
class DatabaseKeyMissingException implements Exception {
  const DatabaseKeyMissingException();

  @override
  String toString() => 'DatabaseKeyMissingException';
}

/// Opens the encrypted DB.
///
/// A new key is only ever created when NO database file exists. If a database
/// exists but the key is missing we refuse to continue, because generating a
/// fresh key would make the old data permanently unreadable.
Future<AppDatabase> openAppDatabase({DbKeyManager? keys}) async {
  final manager = keys ?? DbKeyManager();
  final file = await databaseFile();

  final String keyHex;
  if (await file.exists()) {
    final existing = await manager.readKeyHex();
    if (existing == null) throw const DatabaseKeyMissingException();
    keyHex = existing;
  } else {
    keyHex = await manager.getOrCreateKeyHex();
  }

  final executor = await openEncryptedExecutor(keyHex);
  final db = AppDatabase(executor);
  await db.customSelect('SELECT 1').get(); // force open + migrations now
  return db;
}

/// Deletes the database (and SQLite side files), the encryption key and every
/// lock secret. After this the app starts as a fresh install.
Future<void> eraseLocalData({
  DbKeyManager? keys,
  SecretStore? secrets,
}) async {
  final file = await databaseFile();
  for (final suffix in const ['', '-wal', '-shm', '-journal']) {
    final f = File('${file.path}$suffix');
    if (await f.exists()) await f.delete();
  }
  await (keys ?? DbKeyManager()).deleteKey();
  await clearAllLockData(secrets ?? SecureStorageSecretStore());
}

/// Everything the app needs before the first frame.
class BootData {
  const BootData({
    required this.db,
    required this.themeMode,
    required this.onboardingDone,
    required this.lockState,
  });

  final AppDatabase db;
  final ThemeMode themeMode;
  final bool onboardingDone;
  final AppLockState lockState;
}

Future<BootData> loadBootData({SecretStore? secrets}) async {
  final store = secrets ?? SecureStorageSecretStore();
  final db = await openAppDatabase();
  try {
    // Idempotent start-up maintenance: default exchange rates (never
    // overwriting user-set ones) and past renewal dates rolled forward.
    await ExchangeRateRepository(db).ensureDefaults();
    await DriftSubscriptionRepository(db).refreshRenewalDates();

    final settings = SettingsRepository(db);
    final themeMode = parseThemeMode(await settings.get(SettingKeys.themeMode));
    final onboardingDone =
        (await settings.get(SettingKeys.onboardingDone)) == 'true';
    final lockState =
        await loadLockState(PinService(store: store), LockPrefs(store));
    return BootData(
      db: db,
      themeMode: themeMode,
      onboardingDone: onboardingDone,
      lockState: lockState,
    );
  } catch (_) {
    await db.close();
    rethrow;
  }
}
