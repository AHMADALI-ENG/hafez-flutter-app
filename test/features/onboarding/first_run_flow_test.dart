import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/router.dart';
import 'package:hafiz/core/security/pin_hasher.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/core/widgets/widgets.dart';
import 'package:hafiz/features/lock/domain/pin_service.dart';
import 'package:hafiz/features/lock/domain/lock_state.dart';
import 'package:hafiz/features/lock/domain/pin_flow_mode.dart';
import 'package:hafiz/features/lock/presentation/lock_controller.dart';
import 'package:hafiz/features/onboarding/presentation/onboarding_controller.dart';
import 'package:hafiz/l10n/app_localizations.dart';

import '../../helpers/data_fakes.dart';
import '../../helpers/fakes.dart';

class Harness {
  Harness({required this.container, required this.settings, required this.store});

  final ProviderContainer container;
  final FakeSettingsRepository settings;
  final MemorySecretStore store;
}

Future<Harness> pumpRouter(
  WidgetTester tester, {
  required String initialLocation,
  bool onboardingDone = false,
}) async {
  final settings = FakeSettingsRepository();
  final store = MemorySecretStore();
  final container = ProviderContainer(
    overrides: [
      ...dataOverrides(settings: settings),
      onboardingDoneProvider
          .overrideWith(() => OnboardingController(onboardingDone)),
      secretStoreProvider.overrideWithValue(store),
      pinServiceProvider.overrideWithValue(
        PinService(
          store: store,
          hasher: const PinHasher(iterations: 5, useIsolate: false),
        ),
      ),
      biometricAuthProvider
          .overrideWithValue(FakeBiometricAuth(available: false)),
      lockControllerProvider
          .overrideWith(() => LockController(AppLockState.disabled)),
    ],
  );
  addTearDown(container.dispose);

  final router = createRouter(
    initialLocation: initialLocation,
    isOnboardingDone: () => container.read(onboardingDoneProvider),
  );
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
  return Harness(container: container, settings: settings, store: store);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

Finder headerWithTitle(String title) => find.descendant(
      of: find.byType(ScreenHeader),
      matching: find.text(title),
    );

void main() {
  group('redirects', () {
    testWidgets('first run: any tab redirects to the splash', (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.home);
      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('after onboarding: first-run screens redirect home',
        (tester) async {
      await pumpRouter(
        tester,
        initialLocation: AppRoutes.splash,
        onboardingDone: true,
      );
      expect(headerWithTitle('Home'), findsOneWidget);
      expect(find.text('Get Started'), findsNothing);
    });
  });

  group('first-run flow', () {
    testWidgets('onboarding -> welcome -> guest -> "Not now" -> home',
        (tester) async {
      final h = await pumpRouter(tester, initialLocation: AppRoutes.splash);

      await tapText(tester, 'Get Started');
      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('Manage All Your Subscriptions'), findsOneWidget);

      await tapText(tester, 'Next');
      expect(find.text('2 of 3'), findsOneWidget);
      await tapText(tester, 'Next');
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('Continue to Hafiz'), findsOneWidget);

      await tapText(tester, 'Continue to Hafiz');
      expect(find.text('Welcome to Hafiz'), findsOneWidget);

      await tapText(tester, 'Continue as Guest');
      expect(find.text('Protect your data'), findsOneWidget);

      await tapText(tester, 'Not now');
      expect(headerWithTitle('Home'), findsOneWidget);
      expect(h.settings.values['onboarding_done'], 'true');
      expect(h.container.read(onboardingDoneProvider), isTrue);
      expect(h.container.read(lockControllerProvider).enabled, isFalse);
    });

    testWidgets('Skip jumps straight to the welcome screen', (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.onboarding);
      await tapText(tester, 'Skip');
      expect(find.text('Welcome to Hafiz'), findsOneWidget);
    });

    testWidgets('sign in and create account are disabled previews',
        (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.welcome);
      await tapText(tester, 'Sign In');

      // The form is a long list; scroll to its end so everything is built.
      await tester.scrollUntilVisible(
        find.text('Continue as Guest'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('coming in a future update'), findsOneWidget);
      final submit = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(submit.onPressed, isNull);

      await tester.ensureVisible(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      // Continue as guest from here still works.
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.text('Protect your data'), findsOneWidget);
    });
  });

  group('PIN flow during first run', () {
    testWidgets('weak PIN is rejected, mismatch restarts, match enables lock',
        (tester) async {
      final h = await pumpRouter(
        tester,
        initialLocation:
            AppRoutes.pinFlow(PinFlowMode.create, fromOnboarding: true),
      );
      expect(find.text('Create a PIN'), findsOneWidget);

      await enterPin(tester, '111111');
      expect(find.text('Choose a less obvious PIN.'), findsOneWidget);
      expect(find.text('Create a PIN'), findsOneWidget);

      await enterPin(tester, '482915');
      expect(find.text('Confirm your PIN'), findsOneWidget);

      await enterPin(tester, '482916');
      expect(
        find.text('The PINs did not match. Start again.'),
        findsOneWidget,
      );
      expect(find.text('Create a PIN'), findsOneWidget);

      await enterPin(tester, '482915');
      await enterPin(tester, '482915');

      // No biometrics on the fake device: the flow finishes and opens the app.
      expect(headerWithTitle('Home'), findsOneWidget);
      expect(h.container.read(lockControllerProvider).enabled, isTrue);
      expect(h.container.read(lockControllerProvider).locked, isFalse);
      expect(h.container.read(onboardingDoneProvider), isTrue);
      expect(await h.container.read(pinServiceProvider).hasPin(), isTrue);
      expect(h.store.data[LockStorageKeys.pinHash], startsWith('v1:5:'));
    });
  });

  group('back navigation (step by step)', () {
    testWidgets('onboarding pages and the splash, one step at a time',
        (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.splash);
      await tapText(tester, 'Get Started');
      await tapText(tester, 'Next');
      expect(find.text('2 of 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('welcome goes back to onboarding, not to the start',
        (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.onboarding);
      await tapText(tester, 'Skip');
      expect(find.text('Welcome to Hafiz'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
    });

    testWidgets('the PIN offer goes back to welcome', (tester) async {
      await pumpRouter(tester, initialLocation: AppRoutes.welcome);
      await tapText(tester, 'Continue as Guest');
      expect(find.text('Protect your data'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Hafiz'), findsOneWidget);
    });
  });
}
