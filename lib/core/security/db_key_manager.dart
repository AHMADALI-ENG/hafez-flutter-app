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
/// unreadable BY DESIGN. The bootstrap flow shows a recovery screen.
class DbKeyManager {
  DbKeyManager({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const _keyName = 'hafiz_db_key_v1';
  final FlutterSecureStorage _storage;

  /// Returns the stored key (64 hex chars) or null if there is none / it is
  /// malformed. Never creates a key.
  Future<String?> readKeyHex() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && _isValidHex(existing)) return existing;
    return null;
  }

  /// Returns the key, creating it if missing. Only call this when no database
  /// file exists yet: if a database exists and its key is missing, generating
  /// a new key would make the data permanently unreadable.
  Future<String> getOrCreateKeyHex() async {
    final existing = await readKeyHex();
    if (existing != null) return existing;

    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _keyName, value: hex);
    return hex;
  }

  /// Used by "erase local data" so old ciphertext can never be reopened.
  Future<void> deleteKey() => _storage.delete(key: _keyName);

  static bool _isValidHex(String s) => RegExp(r'^[0-9a-f]{64}$').hasMatch(s);
}
