import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Creates and stores the SQLCipher key.
///
/// - 256-bit random key from a CSPRNG, generated on first launch.
/// - Stored in Android Keystore-backed secure storage; never written to disk
///   in plain form, never logged, never hard-coded.
/// - The user does not type or know this key. Portable backups (later step)
///   use a separate passphrase-derived key.
///
/// If the key is lost (app data wiped, Keystore reset) the database becomes
/// unreadable BY DESIGN. The bootstrap flow handles this with a recovery
/// screen (restore from backup or start fresh).
class DbKeyManager {
  DbKeyManager({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _keyName = 'hafiz_db_key_v1';
  final FlutterSecureStorage _storage;

  /// Returns the key as 64 hex chars, creating it if missing.
  Future<String> getOrCreateKeyHex() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && _isValidHex(existing)) return existing;

    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _keyName, value: hex);
    return hex;
  }

  /// Used by "Clear All Local Data" so old ciphertext can never be reopened.
  Future<void> deleteKey() => _storage.delete(key: _keyName);

  static bool _isValidHex(String s) => RegExp(r'^[0-9a-f]{64}$').hasMatch(s);
}
