import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

/// Overridden in main() with the opened, encrypted database.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);
