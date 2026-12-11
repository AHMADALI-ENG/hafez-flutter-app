import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/security/pbkdf2.dart';

String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

String derive(String password, String salt, int iterations, int length) => hex(
      pbkdf2HmacSha256(
        password: utf8.encode(password),
        salt: utf8.encode(salt),
        iterations: iterations,
        length: length,
      ),
    );

void main() {
  // Reference vectors for PBKDF2-HMAC-SHA256 (checked against Python hashlib).
  group('pbkdf2HmacSha256', () {
    test('1 iteration, 32 bytes', () {
      expect(
        derive('password', 'salt', 1, 32),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
    });

    test('2 iterations, 32 bytes', () {
      expect(
        derive('password', 'salt', 2, 32),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
      );
    });

    test('4096 iterations, 32 bytes', () {
      expect(
        derive('password', 'salt', 4096, 32),
        'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
      );
    });

    test('64 bytes spans two blocks', () {
      expect(
        derive('passwd', 'salt', 1, 64),
        '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc'
        '49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783',
      );
    });

    test('rejects invalid arguments', () {
      expect(() => derive('p', 's', 0, 32), throwsArgumentError);
      expect(() => derive('p', 's', 1, 0), throwsArgumentError);
    });
  });

  group('constantTimeEquals', () {
    test('compares contents and length', () {
      expect(constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
      expect(constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
      expect(constantTimeEquals([1, 2, 3], [1, 2]), isFalse);
      expect(constantTimeEquals(<int>[], <int>[]), isTrue);
    });
  });
}
