import 'package:flutter/material.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/l10n/app_localizations.dart';

/// Wraps [child] with the real theme and localizations for widget tests.
Widget wrapForTest(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}
