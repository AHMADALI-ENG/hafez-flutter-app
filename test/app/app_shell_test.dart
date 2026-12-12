import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/router.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/core/widgets/widgets.dart';
import 'package:hafiz/l10n/app_localizations.dart';

import '../helpers/data_fakes.dart';

Future<void> pumpRouterApp(WidgetTester tester) async {
  final router = createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: dataOverrides(),
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder headerWithTitle(String title) => find.descendant(
      of: find.byType(ScreenHeader),
      matching: find.text(title),
    );

void main() {
  testWidgets('starts on Home with all five tabs visible', (tester) async {
    await pumpRouterApp(tester);

    expect(headerWithTitle('Home'), findsOneWidget);
    for (final label in ['Home', 'Subs', 'Calendar', 'Budget', 'Reports']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('tapping a tab switches the screen', (tester) async {
    await pumpRouterApp(tester);

    await tester.tap(find.text('Subs'));
    await tester.pumpAndSettle();
    expect(headerWithTitle('Subscriptions'), findsOneWidget);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(headerWithTitle('Reports'), findsOneWidget);
  });

  testWidgets('unknown route shows the error view', (tester) async {
    final router = createRouter(initialLocation: '/does-not-exist');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
  });
}
