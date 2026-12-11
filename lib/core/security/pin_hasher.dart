import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'pbkdf2.dart';

/// Salted PIN hashing. Stored format: `v1:<iterations>:<salt b64>:<hash b64>`.
/// The iteration count lives inside the stored value, so it can be raised in
/// the future without breaking existing PINs.
class PinHasher {
  const PinHasher({
    this.iterations = defaultIterations,
    this.useIsolate = true,
  });

  static const int defaultIterations = 100000;
  static const int saltLength = 16;
  static const int hashLength = 32;

  /// Upper bound accepted when verifying, so a tampered stored value cannot
  /// make the app burn CPU for minutes.
  static const int maxAcceptedIterations = 2000000;

  final int iterations;

  /// Run the derivation in a background isolate (always true in the app).
  /// Unit tests turn this off.
  final bool useIsolate;

  Future<String> hash(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(saltLength, (_) => random.nextInt(256)),
    );
    final digest = await _derive(pin, salt, iterations);
    return 'v1:$iterations:${base64Encode(salt)}:${base64Encode(digest)}';
  }

  Future<bool> verify(String pin, String stored) async {
    final parts = stored.split(':');
    if (parts.length != 4 || parts[0] != 'v1') return false;

    final count = int.tryParse(parts[1]);
    if (count == null || count < 1 || count > maxAcceptedIterations) {
      return false;
    }

    final Uint8List salt;
    final Uint8List expected;
    try {
      salt = base64Decode(parts[2]);
      expected = base64Decode(parts[3]);
    } on FormatException {
      return false;
    }

    final actual = await _derive(pin, salt, count);
    return constantTimeEquals(actual, expected);
  }

  Future<Uint8List> _derive(String pin, Uint8List salt, int rounds) {
    final password = utf8.encode(pin);
    if (!useIsolate) {
      return Future<Uint8List>.value(
        pbkdf2HmacSha256(
          password: password,
          salt: salt,
          iterations: rounds,
          length: hashLength,
        ),
      );
    }
    return Isolate.run(
      () => pbkdf2HmacSha256(
        password: password,
        salt: salt,
        iterations: rounds,
        length: hashLength,
      ),
    );
  }
}
