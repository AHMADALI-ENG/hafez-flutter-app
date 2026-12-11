import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Erases all local data and restarts the app's boot sequence.
/// Overridden by the bootstrap widget; used by "Forgot PIN" and recovery.
final appResetProvider = Provider<Future<void> Function()>(
  (ref) => throw UnimplementedError('appResetProvider must be overridden'),
);
