import 'package:flutter/foundation.dart' show immutable;

import '../../../core/security/pin_hasher.dart';
import '../../../core/security/secret_store.dart';
import 'pin_policy.dart';

/// Keys under which lock data lives in the [SecretStore].
abstract final class LockStorageKeys {
  static const String pinHash = 'lock_pin_hash_v1';
  static const String failedAttempts = 'lock_failed_attempts';
  static const String lockedUntilMs = 'lock_locked_until_ms';
  static const String biometricsEnabled = 'lock_biometrics_enabled';
  static const String autoLockSeconds = 'lock_auto_lock_seconds';

  static const List<String> all = <String>[
    pinHash,
    failedAttempts,
    lockedUntilMs,
    biometricsEnabled,
    autoLockSeconds,
  ];
}

/// Brute-force protection: the first five wrong PINs are free, then every
/// further wrong PIN locks entry for 30s, 1m, 2m, 4m ... capped at 30 minutes.
abstract final class LockoutPolicy {
  static const int freeAttempts = 5;
  static const Duration baseDelay = Duration(seconds: 30);
  static const Duration maxDelay = Duration(minutes: 30);

  static Duration delayAfter(int failedAttempts) {
    if (failedAttempts < freeAttempts) return Duration.zero;
    final doublings = failedAttempts - freeAttempts;
    if (doublings >= 6) return maxDelay;
    final delay = baseDelay * (1 << doublings);
    return delay > maxDelay ? maxDelay : delay;
  }
}

enum PinVerifyStatus { ok, wrong, lockedOut }

@immutable
class PinVerifyResult {
  const PinVerifyResult(
    this.status, {
    this.retryAfter,
    this.failedAttempts = 0,
  });

  final PinVerifyStatus status;

  /// For [PinVerifyStatus.lockedOut]: time left. For a wrong PIN that
  /// triggered a lockout: the lockout that was just applied.
  final Duration? retryAfter;
  final int failedAttempts;

  bool get isOk => status == PinVerifyStatus.ok;
}

/// PIN storage + verification + lockout. Pure Dart over a [SecretStore], so it
/// is fully unit-testable.
class PinService {
  PinService({
    required SecretStore store,
    PinHasher hasher = const PinHasher(),
    DateTime Function()? now,
  })  : _store = store,
        _hasher = hasher,
        _now = now ?? DateTime.now;

  final SecretStore _store;
  final PinHasher _hasher;
  final DateTime Function() _now;

  Future<bool> hasPin() async =>
      (await _store.read(LockStorageKeys.pinHash)) != null;

  Future<void> setPin(String pin) async {
    if (!PinPolicy.isWellFormed(pin)) {
      throw ArgumentError('PIN must be exactly ${PinPolicy.length} digits');
    }
    final hash = await _hasher.hash(pin);
    await _store.write(LockStorageKeys.pinHash, hash);
    await _resetFailures();
  }

  /// Time left on the current lockout, or null if entry is allowed.
  Future<Duration?> remainingLockout() async {
    final raw = await _store.read(LockStorageKeys.lockedUntilMs);
    final until = int.tryParse(raw ?? '');
    if (until == null) return null;
    final remaining =
        DateTime.fromMillisecondsSinceEpoch(until).difference(_now());
    if (remaining <= Duration.zero) return null;
    // A device clock jump must never lock the user out for longer than the
    // policy maximum.
    return remaining > LockoutPolicy.maxDelay
        ? LockoutPolicy.maxDelay
        : remaining;
  }

  Future<PinVerifyResult> verify(String pin) async {
    final locked = await remainingLockout();
    if (locked != null) {
      return PinVerifyResult(
        PinVerifyStatus.lockedOut,
        retryAfter: locked,
        failedAttempts: await _failedAttempts(),
      );
    }

    // Count the attempt BEFORE checking it, so killing the app mid-check
    // cannot be used to get free guesses.
    final attempt = await _failedAttempts() + 1;
    await _store.write(LockStorageKeys.failedAttempts, '$attempt');

    final stored = await _store.read(LockStorageKeys.pinHash);
    final ok = stored != null &&
        PinPolicy.isWellFormed(pin) &&
        await _hasher.verify(pin, stored);

    if (ok) {
      await _resetFailures();
      return const PinVerifyResult(PinVerifyStatus.ok);
    }

    final delay = LockoutPolicy.delayAfter(attempt);
    if (delay > Duration.zero) {
      final until = _now().add(delay).millisecondsSinceEpoch;
      await _store.write(LockStorageKeys.lockedUntilMs, '$until');
      return PinVerifyResult(
        PinVerifyStatus.wrong,
        retryAfter: delay,
        failedAttempts: attempt,
      );
    }
    return PinVerifyResult(PinVerifyStatus.wrong, failedAttempts: attempt);
  }

  /// Removes the PIN and all lockout state.
  Future<void> clear() async {
    await _store.delete(LockStorageKeys.pinHash);
    await _resetFailures();
  }

  Future<int> _failedAttempts() async =>
      int.tryParse(await _store.read(LockStorageKeys.failedAttempts) ?? '') ??
      0;

  Future<void> _resetFailures() async {
    await _store.delete(LockStorageKeys.failedAttempts);
    await _store.delete(LockStorageKeys.lockedUntilMs);
  }
}

/// Non-secret lock preferences, stored next to the PIN hash.
class LockPrefs {
  LockPrefs(this._store);

  /// Allowed auto-lock delays in seconds: immediately, 1, 5, 15 minutes.
  static const List<int> allowedAutoLockSeconds = <int>[0, 60, 300, 900];
  static const int defaultAutoLockSeconds = 60;

  final SecretStore _store;

  Future<bool> biometricsEnabled() async =>
      (await _store.read(LockStorageKeys.biometricsEnabled)) == 'true';

  Future<void> setBiometricsEnabled({required bool enabled}) {
    return enabled
        ? _store.write(LockStorageKeys.biometricsEnabled, 'true')
        : _store.delete(LockStorageKeys.biometricsEnabled);
  }

  Future<int> autoLockSeconds() async {
    final raw = int.tryParse(
      await _store.read(LockStorageKeys.autoLockSeconds) ?? '',
    );
    if (raw != null && allowedAutoLockSeconds.contains(raw)) return raw;
    return defaultAutoLockSeconds;
  }

  Future<void> setAutoLockSeconds(int seconds) {
    if (!allowedAutoLockSeconds.contains(seconds)) {
      throw ArgumentError.value(seconds, 'seconds');
    }
    return _store.write(LockStorageKeys.autoLockSeconds, '$seconds');
  }

  Future<void> clear() async {
    await _store.delete(LockStorageKeys.biometricsEnabled);
    await _store.delete(LockStorageKeys.autoLockSeconds);
  }
}

/// Wipes every lock-related secret (used by "erase local data").
Future<void> clearAllLockData(SecretStore store) async {
  for (final key in LockStorageKeys.all) {
    await store.delete(key);
  }
}
