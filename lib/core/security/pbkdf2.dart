import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2 with HMAC-SHA256 (RFC 8018). Checked against the standard test
/// vectors in test/core/security/pbkdf2_test.dart.
///
/// This is CPU-heavy by design: call it off the UI thread (see PinHasher).
Uint8List pbkdf2HmacSha256({
  required List<int> password,
  required List<int> salt,
  required int iterations,
  required int length,
}) {
  if (iterations < 1) throw ArgumentError.value(iterations, 'iterations');
  if (length < 1) throw ArgumentError.value(length, 'length');

  final hmac = Hmac(sha256, password);
  const hashLength = 32;
  final blockCount = (length + hashLength - 1) ~/ hashLength;
  final result = BytesBuilder(copy: false);

  for (var block = 1; block <= blockCount; block++) {
    final index = ByteData(4)..setUint32(0, block); // big-endian
    var u = hmac.convert(<int>[...salt, ...index.buffer.asUint8List()]).bytes;
    final t = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var k = 0; k < t.length; k++) {
        t[k] ^= u[k];
      }
    }
    result.add(t);
  }
  return Uint8List.fromList(result.toBytes().sublist(0, length));
}

/// Compares two byte lists without exiting early, so timing does not reveal
/// how many leading bytes matched.
bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
