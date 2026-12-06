import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Keys used in the AppSettings table.
abstract final class SettingKeys {
  static const language = 'language'; // 'en' (Phase 2: 'ar')
  static const themeMode = 'theme_mode'; // 'light' | 'dark' | 'system'
  static const baseCurrency = 'base_currency'; // 'USD'
  static const defaultLeadDays = 'default_lead_days'; // '3'
  static const renewalRemindersOn = 'renewal_reminders_on';
  static const budgetAlertsOn = 'budget_alerts_on';
  static const onboardingDone = 'onboarding_done';
  static const appLockEnabled = 'app_lock_enabled';
}

@DriftDatabase(
  tables: [
    Categories,
    Subscriptions,
    Payments,
    Budgets,
    ExchangeRates,
    AppNotifications,
    AppSettings,
    RecentSearches,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seed();
        },
        onUpgrade: (m, from, to) async {
          // Add stepwise migrations here. Never edit past steps.
        },
        beforeOpen: (details) async {
          // Referential integrity is OFF by default in SQLite.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seed() async {
    // Stable IDs so seeded categories merge cleanly across devices on sync.
    const seeds = <(String, String, String, String)>[
      ('cat_entertainment', 'Entertainment & Media', 'movie', '#7E3D39'),
      ('cat_productivity', 'Productivity & Software', 'work', '#0A5C43'),
      ('cat_cloud', 'Cloud Storage', 'cloud', '#0F766E'),
      ('cat_health', 'Health & Fitness', 'fitness_center', '#C2881E'),
      ('cat_utilities', 'Utilities', 'bolt', '#4A6457'),
      ('cat_other', 'Other', 'category', '#6F7973'),
    ];
    await batch((b) {
      b.insertAll(categories, [
        for (var i = 0; i < seeds.length; i++)
          CategoriesCompanion.insert(
            id: Value(seeds[i].$1),
            name: seeds[i].$2,
            iconKey: Value(seeds[i].$3),
            colorHex: Value(seeds[i].$4),
            sortOrder: Value(i),
            isSystem: const Value(true),
          ),
      ]);
      b.insertAll(appSettings, [
        AppSettingsCompanion.insert(key: SettingKeys.language, value: 'en'),
        AppSettingsCompanion.insert(key: SettingKeys.themeMode, value: 'light'),
        AppSettingsCompanion.insert(key: SettingKeys.baseCurrency, value: 'USD'),
        AppSettingsCompanion.insert(key: SettingKeys.defaultLeadDays, value: '3'),
        AppSettingsCompanion.insert(
            key: SettingKeys.renewalRemindersOn, value: 'true'),
        AppSettingsCompanion.insert(
            key: SettingKeys.budgetAlertsOn, value: 'true'),
        AppSettingsCompanion.insert(
            key: SettingKeys.onboardingDone, value: 'false'),
        AppSettingsCompanion.insert(
            key: SettingKeys.appLockEnabled, value: 'false'),
      ]);
    });
  }
}
