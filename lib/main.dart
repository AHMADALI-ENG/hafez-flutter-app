import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/database/app_database.dart';
import 'core/providers/database_provider.dart';
import 'core/settings/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await openAppDatabase();
  final savedMode =
      await SettingsRepository(db).get(SettingKeys.themeMode);

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        themeModeProvider.overrideWith(
          () => ThemeModeController(parseThemeMode(savedMode)),
        ),
      ],
      child: const HafizApp(),
    ),
  );
}
