import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

class DatabaseUnreadableException implements Exception {
  const DatabaseUnreadableException(this.cause);
  final Object cause;
  @override
  String toString() => 'DatabaseUnreadableException: $cause';
}

Future<File> databaseFile() async {
  // Application *support* dir: private to the app, not user-visible.
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'hafiz.db'));
}

/// Opens the SQLCipher-encrypted database with [keyHex] (64 hex chars).
Future<QueryExecutor> openEncryptedExecutor(String keyHex) async {
  // Never interpolate anything that isn't validated hex into PRAGMA.
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(keyHex)) {
    throw ArgumentError('Invalid database key format');
  }
  final file = await databaseFile();

  return NativeDatabase.createInBackground(
    file,
    isolateSetup: () async {
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    },
    setup: (Database raw) {
      // Fail loudly if we accidentally got plain SQLite (= unencrypted DB).
      final cipher = raw.select('PRAGMA cipher_version;');
      if (cipher.isEmpty) {
        throw StateError('SQLCipher is not available; refusing to open DB.');
      }
      raw.execute("PRAGMA key = \"x'$keyHex'\";");
      // Forces key verification now: throws if the key is wrong/DB corrupt.
      try {
        raw.execute('SELECT count(*) FROM sqlite_master;');
      } on SqliteException catch (e) {
        throw DatabaseUnreadableException(e);
      }
    },
  );
}
