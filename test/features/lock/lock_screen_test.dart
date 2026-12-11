import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/security/pin_hasher.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/features/lock/domain/lock_state.dart';
import 'package:hafiz/features/lock/domain/pin_service.dart';
import 'package:hafiz/features/lock/presentation/lock_controller.dart';
import 'package:hafiz/features/lock/presentation/lock_gate.dart';
import 'package:hafiz/features/lock/presentation/lock_screen.dart';
import 'package:hafiz/l10n/app_localizations.dart';

import '../../helpers/fakes.dart';

const String _pin = '482915';

Future<ProviderContainer> pumpLockScreen(
  WidgetTester tester, {
  AppLockState state = const AppLockState(enabled: true, locked: true),
  FakeBiometricAuth? biometrics,
  Widget? home,
}) async {
  final store = MemorySecretStore();
  final pins = PinService(
    store: store,
    hasher: const PinHasher(iterations: 5, useIsolate: false),
  );
  await pins.setPin(_pin);

  final container = ProviderContainer(
    overrides: [
      secretStoreProvider.overrideWithValue(store),
      pinServiceProvider.overrideWithValue(pins),
      biometricAuthProvider
          .overrideWithValue(biometrics ?? FakeBiometricAuth(succeeds: false)),
      lockControllerProvider.overrideWith(() => LockController(state)),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home ?? const LockScreen(),
      ),
    ),
  );
  await tester.pump();
  return container;
}

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  // Let the (async) verification finish, then rebuild.
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows the keypad and no error at first', (tester) async {
    await pumpLockScreen(tester);
    expect(find.text('Hafiz is locked'), findsOneWidget);
    for (final digit in '0123456789'.split('')) {
      expect(find.text(digit), findsOneWidget, reason: digit);
    }
    expect(find.text('Wrong PIN. Try again.'), findsNothing);
  });

  testWidgets('a wrong PIN shows an error and stays locked', (tester) async {
    final container = await pumpLockScreen(tester);
    await enterPin(tester, '111111');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    expect(container.read(lockControllerProvider).locked, isTrue);
  });

  testWidgets('the correct PIN unlocks', (tester) async {
    final container = await pumpLockScreen(tester);
    await enterPin(tester, _pin);
    expect(container.read(lockControllerProvider).locked, isFalse);
  });

  testWidgets('after 5 wrong PINs entry is blocked with a countdown',
      (tester) async {
    await pumpLockScreen(tester);
    for (var i = 0; i < 5; i++) {
      await enterPin(tester, '111111');
    }
    expect(find.textContaining('Too many attempts'), findsOneWidget);
    expect(find.textContaining('0:30'), findsOneWidget);

    // Digits are ignored while locked out.
    await tester.tap(find.text('4'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 31));
    expect(find.textContaining('Too many attempts'), findsNothing);

    // Dispose the screen so its countdown timer is cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shows the biometric button when enabled', (tester) async {
    await pumpLockScreen(
      tester,
      state: const AppLockState(
        enabled: true,
        locked: true,
        biometricsEnabled: true,
      ),
    );
    expect(find.byIcon(Icons.fingerprint), findsOneWidget);
  });

  testWidgets('hides the biometric button when not enabled', (tester) async {
    await pumpLockScreen(tester);
    expect(find.byIcon(Icons.fingerprint), findsNothing);
  });

  testWidgets('a successful biometric prompt unlocks on its own',
      (tester) async {
    final container = await pumpLockScreen(
      tester,
      state: const AppLockState(
        enabled: true,
        locked: true,
        biometricsEnabled: true,
      ),
      biometrics: FakeBiometricAuth(),
    );
    await tester.pump();
    await tester.pump();
    expect(container.read(lockControllerProvider).locked, isFalse);
  });

  group('LockGate', () {
    testWidgets('hides app content while locked and shows it after unlock',
        (tester) async {
      final container = await pumpLockScreen(
        tester,
        home: const LockGate(child: Scaffold(body: Text('SECRET CONTENT'))),
      );
      // Locked: content is offstage, lock screen is visible.
      expect(find.text('SECRET CONTENT'), findsNothing);
      expect(find.text('Hafiz is locked'), findsOneWidget);

      await enterPin(tester, _pin);
      await tester.pump();
      expect(container.read(lockControllerProvider).locked, isFalse);
      expect(find.text('SECRET CONTENT'), findsOneWidget);
      expect(find.text('Hafiz is locked'), findsNothing);
    });

    testWidgets('does not lock when the PIN is off', (tester) async {
      await pumpLockScreen(
        tester,
        state: AppLockState.disabled,
        home: const LockGate(child: Scaffold(body: Text('OPEN CONTENT'))),
      );
      expect(find.text('OPEN CONTENT'), findsOneWidget);
    });
  });
}
