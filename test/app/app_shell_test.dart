import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Finder navLabel(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(navLabel(label));
  await tester.pumpAndSettle();
}

/// Simulates the Android system back button / gesture.
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts on Home with the five tabs and no back arrow',
      (tester) async {
    await pumpRouterApp(tester);
    expect(headerWithTitle('Home'), findsOneWidget);
    for (final label in ['Home', 'Subs', 'Calendar', 'Budget', 'Settings']) {
      expect(navLabel(label), findsOneWidget, reason: label);
    }
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('Reports is no longer a tab', (tester) async {
    await pumpRouterApp(tester);
    expect(navLabel('Reports'), findsNothing);
  });

  testWidgets('tapping a tab switches the screen', (tester) async {
    await pumpRouterApp(tester);
    await openTab(tester, 'Subs');
    expect(headerWithTitle('Subscriptions'), findsOneWidget);
    await openTab(tester, 'Settings');
    expect(headerWithTitle('Settings'), findsOneWidget);
  });

  testWidgets('the back arrow walks the visited tabs one step at a time',
      (tester) async {
    await pumpRouterApp(tester);
    await openTab(tester, 'Subs');
    await openTab(tester, 'Calendar');
    expect(headerWithTitle('Calendar'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(headerWithTitle('Subscriptions'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(headerWithTitle('Home'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing); // root: nothing to go back to
  });

  testWidgets('system back does the same, step by step', (tester) async {
    await pumpRouterApp(tester);
    await openTab(tester, 'Subs');
    await openTab(tester, 'Calendar');

    await systemBack(tester);
    expect(headerWithTitle('Subscriptions'), findsOneWidget);
    await systemBack(tester);
    expect(headerWithTitle('Home'), findsOneWidget);
  });

  testWidgets('tapping the tab you came from does not stack history',
      (tester) async {
    await pumpRouterApp(tester);
    await openTab(tester, 'Subs');
    await openTab(tester, 'Home');
    expect(headerWithTitle('Home'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('Reports opens full screen from Home and back returns to Home',
      (tester) async {
    await pumpRouterApp(tester);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing); // full screen

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(headerWithTitle('Home'), findsOneWidget);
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
