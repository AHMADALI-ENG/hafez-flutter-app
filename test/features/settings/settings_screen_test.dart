import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/router.dart';
import 'package:hafiz/core/widgets/widgets.dart';
import 'package:hafiz/features/lock/presentation/lock_controller.dart';

import '../../helpers/data_fakes.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';

Finder headerWithTitle(String title) => find.descendant(
      of: find.byType(ScreenHeader),
      matching: find.text(title),
    );

void main() {
  testWidgets('choosing a theme is saved', (tester) async {
    final settings = FakeSettingsRepository();
    await pumpRouted(
      tester,
      overrides: dataOverrides(settings: settings),
      initialLocation: AppRoutes.settings,
    );
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.values['theme_mode'], 'dark');
  });

  testWidgets('Security opens full screen and back returns to Settings',
      (tester) async {
    await pumpRouted(
      tester,
      overrides: [
        ...dataOverrides(),
        biometricAvailableProvider.overrideWith((ref) async => false),
      ],
      initialLocation: AppRoutes.settings,
    );
    await tester.tap(find.text('Security'));
    await tester.pumpAndSettle();
    expect(find.text('App lock'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(headerWithTitle('Settings'), findsOneWidget);
  });
}
