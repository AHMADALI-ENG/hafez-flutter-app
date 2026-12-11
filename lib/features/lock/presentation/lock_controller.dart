import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_auth.dart';
import '../../../core/security/secret_store.dart';
import '../domain/lock_state.dart';
import '../domain/pin_service.dart';

final secretStoreProvider =
    Provider<SecretStore>((ref) => SecureStorageSecretStore());

final pinServiceProvider = Provider<PinService>(
  (ref) => PinService(store: ref.watch(secretStoreProvider)),
);

final lockPrefsProvider = Provider<LockPrefs>(
  (ref) => LockPrefs(ref.watch(secretStoreProvider)),
);

final biometricAuthProvider =
    Provider<BiometricAuth>((ref) => LocalBiometricAuth());

final biometricAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(biometricAuthProvider).isAvailable(),
);

final lockControllerProvider =
    NotifierProvider<LockController, AppLockState>(LockController.new);

/// Owns the lock state and every operation that changes it.
/// The initial value is loaded before the first frame (see bootstrap).
class LockController extends Notifier<AppLockState> {
  LockController([this._initial = AppLockState.disabled]);

  final AppLockState _initial;
  DateTime? _backgroundedAt;

  @override
  AppLockState build() => _initial;

  PinService get _pins => ref.read(pinServiceProvider);
  LockPrefs get _prefs => ref.read(lockPrefsProvider);
  BiometricAuth get _biometrics => ref.read(biometricAuthProvider);

  /// Verifies the PIN and unlocks the app on success.
  Future<PinVerifyResult> verify(String pin) async {
    final result = await _pins.verify(pin);
    if (result.isOk) state = state.copyWith(locked: false);
    return result;
  }

  /// Verifies the PIN without changing the lock state (change/disable flows).
  /// Shares the same attempt counter and lockout as [verify].
  Future<PinVerifyResult> checkPin(String pin) => _pins.verify(pin);

  /// Sets or replaces the PIN and turns the lock on.
  Future<void> setPin(String pin) async {
    await _pins.setPin(pin);
    state = state.copyWith(enabled: true, locked: false);
  }

  /// Removes the PIN. Callers must have verified the current PIN first.
  Future<void> disable() async {
    await _pins.clear();
    await _prefs.clear();
    state = AppLockState.disabled;
  }

  void lockNow() {
    if (state.enabled) state = state.copyWith(locked: true);
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    if (!state.enabled || !state.biometricsEnabled) return false;
    final ok = await _biometrics.authenticate(reason);
    if (ok) state = state.copyWith(locked: false);
    return ok;
  }

  /// Turns biometric unlock on after the user proves it works.
  Future<bool> enableBiometrics(String reason) async {
    if (!state.enabled) return false;
    final ok = await _biometrics.authenticate(reason);
    if (!ok) return false;
    await _prefs.setBiometricsEnabled(enabled: true);
    state = state.copyWith(biometricsEnabled: true);
    return true;
  }

  Future<void> disableBiometrics() async {
    await _prefs.setBiometricsEnabled(enabled: false);
    state = state.copyWith(biometricsEnabled: false);
  }

  Future<void> setAutoLockSeconds(int seconds) async {
    await _prefs.setAutoLockSeconds(seconds);
    state = state.copyWith(autoLockSeconds: seconds);
  }

  // --- lifecycle (called by LockGate) -------------------------------------

  void onBackgrounded(DateTime now) {
    if (!state.enabled || state.locked) return;
    _backgroundedAt = now;
    // "Immediately": lock before the system takes the recents thumbnail.
    if (state.autoLockSeconds == 0) state = state.copyWith(locked: true);
  }

  void onResumed(DateTime now) {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (since == null || !state.enabled || state.locked) return;
    final away = now.difference(since);
    // A negative duration means the clock moved backwards: lock to be safe.
    if (away.isNegative || away.inSeconds >= state.autoLockSeconds) {
      state = state.copyWith(locked: true);
    }
  }
}
