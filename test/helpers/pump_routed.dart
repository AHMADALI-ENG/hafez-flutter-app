import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hafiz/app/router.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/l10n/app_localizations.dart';

/// Pumps the real router with the given provider overrides on a tall screen
/// (so long forms need no scrolling).
Future<GoRouter> pumpRouted(
  WidgetTester tester, {
  required List<Override> overrides,
  String initialLocation = AppRoutes.home,
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  final router = createRouter(initialLocation: initialLocation);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
