import 'package:flutter/foundation.dart' show immutable;

import 'pin_service.dart';

@immutable
class AppLockState {
  const AppLockState({
    required this.enabled,
    required this.locked,
    this.biometricsEnabled = false,
    this.autoLockSeconds = LockPrefs.defaultAutoLockSeconds,
  });

  /// No PIN set: the app never locks.
  static const AppLockState disabled = AppLockState(enabled: false, locked: false);

  /// A PIN exists (lock feature is on).
  final bool enabled;

  /// The lock screen is currently covering the app.
  final bool locked;
  final bool biometricsEnabled;

  /// How long the app may stay in the background before locking (0 = at once).
  final int autoLockSeconds;

  AppLockState copyWith({
    bool? enabled,
    bool? locked,
    bool? biometricsEnabled,
    int? autoLockSeconds,
  }) {
    return AppLockState(
      enabled: enabled ?? this.enabled,
      locked: locked ?? this.locked,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppLockState &&
      other.enabled == enabled &&
      other.locked == locked &&
      other.biometricsEnabled == biometricsEnabled &&
      other.autoLockSeconds == autoLockSeconds;

  @override
  int get hashCode =>
      Object.hash(enabled, locked, biometricsEnabled, autoLockSeconds);
}

/// Initial state at app start: if a PIN exists the app starts locked.
Future<AppLockState> loadLockState(PinService pins, LockPrefs prefs) async {
  if (!await pins.hasPin()) return AppLockState.disabled;
  return AppLockState(
    enabled: true,
    locked: true,
    biometricsEnabled: await prefs.biometricsEnabled(),
    autoLockSeconds: await prefs.autoLockSeconds(),
  );
}
