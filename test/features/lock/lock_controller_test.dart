import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/security/pin_hasher.dart';
import 'package:hafiz/features/lock/domain/lock_state.dart';
import 'package:hafiz/features/lock/domain/pin_service.dart';
import 'package:hafiz/features/lock/presentation/lock_controller.dart';

import '../../helpers/fakes.dart';

const PinHasher _fast = PinHasher(iterations: 5, useIsolate: false);
const String _pin = '482915';

ProviderContainer makeContainer({
  AppLockState initial = AppLockState.disabled,
  MemorySecretStore? store,
  FakeBiometricAuth? biometrics,
}) {
  final secrets = store ?? MemorySecretStore();
  final container = ProviderContainer(
    overrides: [
      secretStoreProvider.overrideWithValue(secrets),
      pinServiceProvider.overrideWithValue(
        PinService(store: secrets, hasher: _fast),
      ),
      biometricAuthProvider
          .overrideWithValue(biometrics ?? FakeBiometricAuth()),
      lockControllerProvider.overrideWith(() => LockController(initial)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('loadLockState', () {
    test('no PIN: lock is disabled and never locks', () async {
      final store = MemorySecretStore();
      final state =
          await loadLockState(PinService(store: store), LockPrefs(store));
      expect(state, AppLockState.disabled);
    });

    test('with a PIN: starts locked and restores preferences', () async {
      final store = MemorySecretStore();
      await PinService(store: store, hasher: _fast).setPin(_pin);
      final prefs = LockPrefs(store);
      await prefs.setBiometricsEnabled(enabled: true);
      await prefs.setAutoLockSeconds(300);

      final state =
          await loadLockState(PinService(store: store, hasher: _fast), prefs);
      expect(state.enabled, isTrue);
      expect(state.locked, isTrue);
      expect(state.biometricsEnabled, isTrue);
      expect(state.autoLockSeconds, 300);
    });
  });

  group('LockController PIN handling', () {
    test('setPin turns the lock on and keeps the app unlocked', () async {
      final container = makeContainer();
      await container.read(lockControllerProvider.notifier).setPin(_pin);
      final state = container.read(lockControllerProvider);
      expect(state.enabled, isTrue);
      expect(state.locked, isFalse);
    });

    test('wrong PIN keeps the app locked, correct PIN unlocks', () async {
      final container = makeContainer();
      final controller = container.read(lockControllerProvider.notifier);
      await controller.setPin(_pin);
      controller.lockNow();
      expect(container.read(lockControllerProvider).locked, isTrue);

      expect((await controller.verify('000000')).isOk, isFalse);
      expect(container.read(lockControllerProvider).locked, isTrue);

      expect((await controller.verify(_pin)).isOk, isTrue);
      expect(container.read(lockControllerProvider).locked, isFalse);
    });

    test('checkPin verifies without unlocking', () async {
      final container = makeContainer();
      final controller = container.read(lockControllerProvider.notifier);
      await controller.setPin(_pin);
      controller.lockNow();
      expect((await controller.checkPin(_pin)).isOk, isTrue);
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    test('lockNow does nothing when no PIN is set', () {
      final container = makeContainer();
      container.read(lockControllerProvider.notifier).lockNow();
      expect(container.read(lockControllerProvider).locked, isFalse);
    });

    test('disable removes the PIN and preferences', () async {
      final store = MemorySecretStore();
      final container = makeContainer(store: store);
      final controller = container.read(lockControllerProvider.notifier);
      await controller.setPin(_pin);
      await controller.setAutoLockSeconds(300);
      await controller.disable();

      expect(container.read(lockControllerProvider), AppLockState.disabled);
      expect(await container.read(pinServiceProvider).hasPin(), isFalse);
      expect(store.data.containsKey(LockStorageKeys.autoLockSeconds), isFalse);
    });
  });

  group('LockController auto-lock', () {
    final t0 = DateTime(2026, 1, 1, 12);

    AppLockState enabled({int autoLock = 60}) => AppLockState(
          enabled: true,
          locked: false,
          autoLockSeconds: autoLock,
        );

    test('stays unlocked for a short absence', () {
      final container = makeContainer(initial: enabled());
      container.read(lockControllerProvider.notifier)
        ..onBackgrounded(t0)
        ..onResumed(t0.add(const Duration(seconds: 30)));
      expect(container.read(lockControllerProvider).locked, isFalse);
    });

    test('locks after a long absence', () {
      final container = makeContainer(initial: enabled());
      container.read(lockControllerProvider.notifier)
        ..onBackgrounded(t0)
        ..onResumed(t0.add(const Duration(seconds: 61)));
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    test('"immediately" locks as soon as the app goes to the background', () {
      final container = makeContainer(initial: enabled(autoLock: 0));
      container.read(lockControllerProvider.notifier).onBackgrounded(t0);
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    test('a clock moved backwards locks the app', () {
      final container = makeContainer(initial: enabled());
      container.read(lockControllerProvider.notifier)
        ..onBackgrounded(t0)
        ..onResumed(t0.subtract(const Duration(hours: 1)));
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    test('never locks when the PIN is off', () {
      final container = makeContainer();
      container.read(lockControllerProvider.notifier)
        ..onBackgrounded(t0)
        ..onResumed(t0.add(const Duration(hours: 5)));
      expect(container.read(lockControllerProvider).locked, isFalse);
    });
  });

  group('LockController biometrics', () {
    test('cannot be enabled without a PIN', () async {
      final bio = FakeBiometricAuth();
      final container = makeContainer(biometrics: bio);
      final ok = await container
          .read(lockControllerProvider.notifier)
          .enableBiometrics('reason');
      expect(ok, isFalse);
      expect(bio.prompts, 0);
    });

    test('enabling requires a successful prompt and persists', () async {
      final store = MemorySecretStore();
      final bio = FakeBiometricAuth(succeeds: false);
      final container = makeContainer(store: store, biometrics: bio);
      final controller = container.read(lockControllerProvider.notifier);
      await controller.setPin(_pin);

      expect(await controller.enableBiometrics('reason'), isFalse);
      expect(container.read(lockControllerProvider).biometricsEnabled, isFalse);

      bio.succeeds = true;
      expect(await controller.enableBiometrics('reason'), isTrue);
      expect(container.read(lockControllerProvider).biometricsEnabled, isTrue);
      expect(await LockPrefs(store).biometricsEnabled(), isTrue);
    });

    test('unlockWithBiometrics only works when enabled', () async {
      final bio = FakeBiometricAuth();
      final container = makeContainer(
        initial: const AppLockState(enabled: true, locked: true),
        biometrics: bio,
      );
      final controller = container.read(lockControllerProvider.notifier);
      expect(await controller.unlockWithBiometrics('r'), isFalse);
      expect(bio.prompts, 0);
      expect(container.read(lockControllerProvider).locked, isTrue);
    });

    test('a successful biometric prompt unlocks', () async {
      final container = makeContainer(
        initial: const AppLockState(
          enabled: true,
          locked: true,
          biometricsEnabled: true,
        ),
      );
      final ok = await container
          .read(lockControllerProvider.notifier)
          .unlockWithBiometrics('r');
      expect(ok, isTrue);
      expect(container.read(lockControllerProvider).locked, isFalse);
    });

    test('a failed biometric prompt keeps the app locked', () async {
      final container = makeContainer(
        initial: const AppLockState(
          enabled: true,
          locked: true,
          biometricsEnabled: true,
        ),
        biometrics: FakeBiometricAuth(succeeds: false),
      );
      final ok = await container
          .read(lockControllerProvider.notifier)
          .unlockWithBiometrics('r');
      expect(ok, isFalse);
      expect(container.read(lockControllerProvider).locked, isTrue);
    });
  });
}
