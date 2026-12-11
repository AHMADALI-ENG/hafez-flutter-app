import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/security/pin_hasher.dart';
import 'package:hafiz/features/lock/domain/pin_policy.dart';
import 'package:hafiz/features/lock/domain/pin_service.dart';

import '../../helpers/fakes.dart';

const PinHasher _fastHasher = PinHasher(iterations: 5, useIsolate: false);

void main() {
  group('PinHasher', () {
    test('stores a versioned, salted hash and never the PIN', () async {
      final stored = await _fastHasher.hash('482915');
      expect(stored, startsWith('v1:5:'));
      expect(stored, isNot(contains('482915')));
    });

    test('same PIN hashes differently each time (random salt)', () async {
      final a = await _fastHasher.hash('482915');
      final b = await _fastHasher.hash('482915');
      expect(a, isNot(b));
      expect(await _fastHasher.verify('482915', a), isTrue);
      expect(await _fastHasher.verify('482915', b), isTrue);
    });

    test('rejects wrong PINs and malformed or tampered values', () async {
      final stored = await _fastHasher.hash('482915');
      expect(await _fastHasher.verify('482916', stored), isFalse);
      expect(await _fastHasher.verify('482915', 'garbage'), isFalse);
      expect(await _fastHasher.verify('482915', 'v2:5:AAAA:AAAA'), isFalse);
      expect(await _fastHasher.verify('482915', 'v1:abc:AAAA:AAAA'), isFalse);
      expect(await _fastHasher.verify('482915', 'v1:5:%%%:%%%'), isFalse);
    });

    test('refuses absurd iteration counts (DoS guard)', () async {
      expect(
        await _fastHasher.verify('482915', 'v1:999999999:AAAA:AAAA'),
        isFalse,
      );
    });

    test('real isolate path matches the in-process path', () async {
      const isolated = PinHasher(iterations: 5);
      final stored = await isolated.hash('482915');
      expect(await _fastHasher.verify('482915', stored), isTrue);
    });
  });

  group('PinPolicy', () {
    test('format: exactly six digits', () {
      expect(PinPolicy.isWellFormed('482915'), isTrue);
      expect(PinPolicy.isWellFormed('48291'), isFalse);
      expect(PinPolicy.isWellFormed('4829155'), isFalse);
      expect(PinPolicy.isWellFormed('48291a'), isFalse);
      expect(PinPolicy.isWellFormed('٤٨٢٩١٥'), isFalse); // non-ASCII digits
    });

    test('rejects trivial PINs', () {
      for (final pin in ['000000', '111111', '123456', '654321', '123123']) {
        expect(PinPolicy.isTooWeak(pin), isTrue, reason: pin);
      }
    });

    test('accepts reasonable PINs', () {
      for (final pin in ['482915', '135790', '907153']) {
        expect(PinPolicy.isTooWeak(pin), isFalse, reason: pin);
      }
    });
  });

  group('LockoutPolicy', () {
    test('free attempts, then doubling delay capped at 30 minutes', () {
      expect(LockoutPolicy.delayAfter(1), Duration.zero);
      expect(LockoutPolicy.delayAfter(4), Duration.zero);
      expect(LockoutPolicy.delayAfter(5), const Duration(seconds: 30));
      expect(LockoutPolicy.delayAfter(6), const Duration(seconds: 60));
      expect(LockoutPolicy.delayAfter(7), const Duration(minutes: 2));
      expect(LockoutPolicy.delayAfter(10), const Duration(minutes: 16));
      expect(LockoutPolicy.delayAfter(11), const Duration(minutes: 30));
      expect(LockoutPolicy.delayAfter(500), const Duration(minutes: 30));
    });
  });

  group('PinService', () {
    late MemorySecretStore store;
    late DateTime now;
    late PinService service;

    setUp(() {
      store = MemorySecretStore();
      now = DateTime(2026, 1, 1, 12);
      service = PinService(store: store, hasher: _fastHasher, now: () => now);
    });

    test('setPin stores only a hash and enables the lock', () async {
      expect(await service.hasPin(), isFalse);
      await service.setPin('482915');
      expect(await service.hasPin(), isTrue);
      expect(store.data[LockStorageKeys.pinHash], isNot(contains('482915')));
    });

    test('setPin rejects malformed PINs', () async {
      await expectLater(service.setPin('12'), throwsArgumentError);
      await expectLater(service.setPin('abcdef'), throwsArgumentError);
      expect(await service.hasPin(), isFalse);
    });

    test('correct PIN verifies, wrong PIN does not', () async {
      await service.setPin('482915');
      expect((await service.verify('482915')).isOk, isTrue);
      final wrong = await service.verify('000000');
      expect(wrong.status, PinVerifyStatus.wrong);
      expect(wrong.failedAttempts, 1);
      expect(wrong.retryAfter, isNull);
    });

    test('verify without a stored PIN fails safely', () async {
      expect((await service.verify('482915')).isOk, isFalse);
    });

    test('5th wrong PIN locks entry for 30s, even for the right PIN', () async {
      await service.setPin('482915');
      for (var i = 1; i <= 4; i++) {
        final r = await service.verify('000000');
        expect(r.status, PinVerifyStatus.wrong);
        expect(r.retryAfter, isNull);
      }
      final fifth = await service.verify('000000');
      expect(fifth.status, PinVerifyStatus.wrong);
      expect(fifth.retryAfter, const Duration(seconds: 30));

      final during = await service.verify('482915');
      expect(during.status, PinVerifyStatus.lockedOut);
      expect(during.retryAfter, const Duration(seconds: 30));

      now = now.add(const Duration(seconds: 31));
      expect((await service.verify('482915')).isOk, isTrue);
    });

    test('attempts during a lockout are not counted', () async {
      await service.setPin('482915');
      for (var i = 0; i < 5; i++) {
        await service.verify('000000');
      }
      await service.verify('000000'); // locked out: ignored
      await service.verify('000000'); // locked out: ignored
      now = now.add(const Duration(seconds: 31));
      final next = await service.verify('000000');
      expect(next.failedAttempts, 6); // 5 earlier + this one, not 8
      expect(next.retryAfter, const Duration(seconds: 60));
    });

    test('success resets the failure counter', () async {
      await service.setPin('482915');
      await service.verify('000000');
      await service.verify('000000');
      expect((await service.verify('482915')).isOk, isTrue);
      final again = await service.verify('000000');
      expect(again.failedAttempts, 1);
    });

    test('a clock jump cannot lock the user out longer than the maximum',
        () async {
      await service.setPin('482915');
      store.data[LockStorageKeys.lockedUntilMs] =
          '${now.add(const Duration(days: 365)).millisecondsSinceEpoch}';
      expect(await service.remainingLockout(), LockoutPolicy.maxDelay);
    });

    test('clear removes the PIN and all lockout state', () async {
      await service.setPin('482915');
      await service.verify('000000');
      await service.clear();
      expect(await service.hasPin(), isFalse);
      expect(store.data.containsKey(LockStorageKeys.failedAttempts), isFalse);
    });

    test('a corrupted stored hash fails closed without throwing', () async {
      store.data[LockStorageKeys.pinHash] = 'not-a-valid-hash';
      final result = await service.verify('482915');
      expect(result.isOk, isFalse);
    });
  });

  group('LockPrefs', () {
    test('auto-lock defaults to 1 minute and validates values', () async {
      final prefs = LockPrefs(MemorySecretStore());
      expect(await prefs.autoLockSeconds(), 60);
      await prefs.setAutoLockSeconds(300);
      expect(await prefs.autoLockSeconds(), 300);
      expect(() => prefs.setAutoLockSeconds(7), throwsArgumentError);
    });

    test('ignores a tampered stored auto-lock value', () async {
      final store = MemorySecretStore();
      store.data[LockStorageKeys.autoLockSeconds] = '999999';
      expect(await LockPrefs(store).autoLockSeconds(), 60);
    });
  });
}
