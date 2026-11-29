import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_window_security.dart';

class _Runner {
  _Runner(this.answer);

  Object? Function() answer;
  final calls = <(String, Map<String, Object?>)>[];

  Future<Object?> call(String method, Map<String, Object?> arguments) async {
    calls.add((method, arguments));
    return answer();
  }
}

void main() {
  group('DesktopWindowSecurity', () {
    test('on Linux nothing is attempted and the answer is "not applied"', () async {
      final runner = _Runner(() => true);
      final security = DesktopWindowSecurity(isWindows: false, call: runner.call);
      expect(await security.setProtected(true), isFalse);
      expect(await security.setProtected(false), isFalse);
      expect(runner.calls, isEmpty);
      expect(security.isProtected, isFalse);
    });

    test('on Windows the runner is asked, and its yes is passed on', () async {
      final runner = _Runner(() => true);
      final security = DesktopWindowSecurity(isWindows: true, call: runner.call);
      expect(await security.setProtected(true), isTrue);
      expect(runner.calls, hasLength(1));
      expect(runner.calls.single.$1, 'setCaptureProtection');
      expect(runner.calls.single.$2, {'enabled': true});
      expect(security.isProtected, isTrue);
      expect(await security.setProtected(false), isTrue);
      expect(runner.calls.last.$1, 'setCaptureProtection');
      expect(runner.calls.last.$2, {'enabled': false});
      expect(security.isProtected, isFalse);
    });

    test('a runner that refuses, or answers nothing useful, is "not applied"', () async {
      for (final answer in <Object?>[false, null, 'yes', 1]) {
        final runner = _Runner(() => answer);
        final security = DesktopWindowSecurity(isWindows: true, call: runner.call);
        expect(await security.setProtected(true), isFalse, reason: '$answer');
        expect(security.isProtected, isFalse, reason: '$answer');
      }
    });

    test('a refused "off" does not claim the windows are unprotected', () async {
      var accept = true;
      final runner = _Runner(() => accept);
      final security = DesktopWindowSecurity(isWindows: true, call: runner.call);
      expect(await security.setProtected(true), isTrue);
      accept = false;
      expect(await security.setProtected(false), isFalse);
      expect(security.isProtected, isTrue);
    });

    test('an error from the channel (an older runner without the call) never reaches the caller', () async {
      final errors = <String>[];
      final security = DesktopWindowSecurity(
        isWindows: true,
        call: (method, arguments) => throw StateError('no such method: $method'),
        onError: (message, error) => errors.add('$message: $error'),
      );
      expect(await security.setProtected(true), isFalse);
      expect(errors, hasLength(1));
      expect(errors.single, contains('setCaptureProtection'));
      expect(security.isProtected, isFalse);
    });

    test('works without an error callback', () async {
      final security = DesktopWindowSecurity(isWindows: true, call: (m, a) => throw StateError('x'));
      expect(await security.setProtected(true), isFalse);
    });
  });
}
