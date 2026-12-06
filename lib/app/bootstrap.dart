import '../core/database/app_database.dart';
import '../core/database/connection.dart';
import '../core/security/db_key_manager.dart';

/// Opens the encrypted DB. Throws [DatabaseUnreadableException] if the key
/// doesn't match (handled by a recovery screen in a later step).
Future<AppDatabase> openAppDatabase() async {
  final keyHex = await DbKeyManager().getOrCreateKeyHex();
  final executor = await openEncryptedExecutor(keyHex);
  final db = AppDatabase(executor);
  await db.customSelect('SELECT 1').get(); // force open + migrations now
  return db;
}
