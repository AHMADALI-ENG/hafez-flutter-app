# Hafiz - Stage 1: project foundation

## Setup (once)
```bash
flutter create --org com.yourname --platforms=android --project-name hafiz hafiz_app
# copy everything from this archive over hafiz_app/ (overwrite pubspec.yaml, lib/, test/)
cd hafiz_app
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs   # generates app_database.g.dart
flutter test
flutter run
```
Expected on screen: "Encrypted vault ready (6 categories)".
If versions in pubspec conflict, run `flutter pub upgrade --major-versions` and tell me the errors.

## Android hardening (android/app/src/main/AndroidManifest.xml)
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
  <!-- Exact alarms: request only if inexact reminders prove unreliable -->
  <application
      android:allowBackup="false"
      android:fullBackupContent="false"
      android:usesCleartextTraffic="false"
      ... >
```
- `allowBackup=false`: Google auto-backup must not copy the encrypted DB (its key lives in the Keystore and would not restore anyway). Our own `.hafiz` backup is the supported path.
- `android/app/build.gradle`: `minSdk = 23`, and for flutter_local_notifications
  `compileOptions { coreLibraryDesugaringEnabled true }` plus
  `coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`.
- Release builds: `minifyEnabled true`, `shrinkResources true`; signing keys only via
  `android/key.properties` (git-ignored).

## Key decisions encoded in the schema
| Decision | Where |
|---|---|
| Offline-first, encrypted at rest | SQLCipher, 256-bit random key in Keystore (`db_key_manager.dart`) |
| Sync-ready | `SyncColumns`: UUID id, createdAt, updatedAt, deletedAt (soft delete), version |
| No float money | integer minor units; `Money.parseToMinor/format` |
| No card numbers | `paymentMethodLabel` + optional `cardLast4` only |
| Manual FX rates | `ExchangeRates.rateScaled` (x1,000,000, integer) |
| Dates without timezone bugs | `YYYY-MM-DD` text for renewal/due dates |
| Duplicate-safe reminders | `AppNotifications.dedupeKey` unique |
| Arabic later | ARB/l10n from day one (`lib/l10n`) |

## Rules for the repository layer (next stages)
1. Every write bumps `updatedAt` and `version`.
2. User-facing deletes are soft (`deletedAt`); every read filters `deletedAt IS NULL`.
3. "Clear All Local Data" = delete DB file + `DbKeyManager.deleteKey()`.
4. Validate in the domain layer too (e.g. `cardLast4` digits only), not just in the UI.
