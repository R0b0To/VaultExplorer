import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/unlock/typed_password.dart';

/// A vault that opens for exactly one password, driven the way the unlock
/// controllers drive [unlockWithWhitespaceFallback].
class _FakeVault {
  _FakeVault(this.realPassword);

  final String realPassword;

  /// Every password that reached "native", in order, byte for byte.
  final sent = <String?>[];
  bool opened = false;
  bool refused = false;

  Future<void> attempt(String? password) async {
    sent.add(password);
    opened = password == realPassword;
    refused = !opened;
  }
}

void main() {
  group('trimmedPasswordFallback', () {
    test('has nothing to offer when there is no surrounding whitespace', () {
      expect(trimmedPasswordFallback('hunter2'), isNull);
      expect(trimmedPasswordFallback('two words'), isNull);
      expect(trimmedPasswordFallback(''), isNull);
    });

    test('removes trailing, leading and both-sided whitespace', () {
      expect(trimmedPasswordFallback('abc '), 'abc');
      expect(trimmedPasswordFallback(' abc'), 'abc');
      expect(trimmedPasswordFallback('  abc  '), 'abc');
      expect(trimmedPasswordFallback('\tabc\n'), 'abc');
    });

    test('keeps whitespace inside the password', () {
      expect(trimmedPasswordFallback(' two  words '), 'two  words');
    });

    test('never offers an empty password', () {
      expect(trimmedPasswordFallback(' '), isNull);
      expect(trimmedPasswordFallback('   '), isNull);
      expect(trimmedPasswordFallback('\t\n'), isNull);
    });
  });

  group('unlockWithWhitespaceFallback', () {
    Future<bool> run(
      _FakeVault vault, {
      required String? typed,
      bool retryAllowed = true,
      bool stillActive = true,
      bool Function()? wasRefused,
      void Function()? onRetry,
    }) {
      return unlockWithWhitespaceFallback(
        typed: typed,
        retryAllowed: retryAllowed,
        attempt: vault.attempt,
        wasRefused: wasRefused ?? () => vault.refused,
        stillActive: () => stillActive,
        onRetry: onRetry,
      );
    }

    test('opens a vault whose password ends in a space, sending that space',
        () async {
      // The reported bug: VeraCrypt opens this vault, and so must the app. The
      // old unlock stripped the space first and could never get in.
      final vault = _FakeVault('correct horse ');

      final retried = await run(vault, typed: 'correct horse ');

      expect(vault.sent, ['correct horse ']);
      expect(vault.opened, isTrue);
      expect(retried, isFalse);
    });

    test('opens a vault whose password begins with a space', () async {
      final vault = _FakeVault(' correct horse');

      await run(vault, typed: ' correct horse');

      expect(vault.sent, [' correct horse']);
      expect(vault.opened, isTrue);
    });

    test('still opens a vault when a stray trailing space was typed', () async {
      // What the old behaviour quietly allowed: the keyboard added a space.
      final vault = _FakeVault('correct horse');

      final retried = await run(vault, typed: 'correct horse ');

      expect(vault.sent, ['correct horse ', 'correct horse']);
      expect(vault.opened, isTrue);
      expect(retried, isTrue);
    });

    test('tries the password as typed first, then at most one more time',
        () async {
      final vault = _FakeVault('something else');

      await run(vault, typed: '  wrong  ');

      expect(vault.sent, ['  wrong  ', 'wrong']);
      expect(vault.opened, isFalse);
    });

    test('does not retry when the first attempt succeeded', () async {
      final vault = _FakeVault('abc ');

      final retried = await run(vault, typed: 'abc ');

      expect(vault.sent.length, 1);
      expect(retried, isFalse);
    });

    test('does not repeat the same attempt when there is nothing to strip',
        () async {
      final vault = _FakeVault('abc');

      final retried = await run(vault, typed: 'abx');

      expect(vault.sent, ['abx']);
      expect(retried, isFalse);
    });

    test('sends a whitespace-only password as typed and never empties it',
        () async {
      final vault = _FakeVault('   ');

      await run(vault, typed: '   ');

      expect(vault.sent, ['   ']);
      expect(vault.opened, isTrue);
    });

    test('does not retry a saved password or a cached key', () async {
      final vault = _FakeVault('abc');

      final retried = await run(vault, typed: 'abc ', retryAllowed: false);

      expect(vault.sent, ['abc ']);
      expect(retried, isFalse);
    });

    test('does not retry when the attempt failed for another reason',
        () async {
      // An I/O error or a cancel is not a wrong password.
      final vault = _FakeVault('abc');

      final retried = await run(
        vault,
        typed: 'abc ',
        wasRefused: () => false,
      );

      expect(vault.sent, ['abc ']);
      expect(retried, isFalse);
    });

    test('does not retry once the caller has gone away', () async {
      final vault = _FakeVault('abc');

      final retried = await run(vault, typed: 'abc ', stillActive: false);

      expect(vault.sent, ['abc ']);
      expect(retried, isFalse);
    });

    test('announces the retry before it happens', () async {
      final vault = _FakeVault('abc');
      final order = <String>[];

      await unlockWithWhitespaceFallback(
        typed: 'abc ',
        retryAllowed: true,
        attempt: (password) async {
          order.add('attempt:$password');
          await vault.attempt(password);
        },
        wasRefused: () => vault.refused,
        stillActive: () => true,
        onRetry: () => order.add('retry'),
      );

      expect(order, ['attempt:abc ', 'retry', 'attempt:abc']);
    });

    test('treats a missing typed password as empty and does not retry',
        () async {
      final vault = _FakeVault('abc');

      final retried = await run(vault, typed: null);

      expect(vault.sent, [null]);
      expect(retried, isFalse);
    });
  });
}
