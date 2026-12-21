import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_qr.dart';
import 'package:vaultexplorer/core/engine/desktop/engine_worker_pool.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';

/// Answers pool calls from a script instead of starting worker isolates (which need the native library).
class _ScriptedPool extends EngineWorkerPool {
  _ScriptedPool(this.answer);

  final Object? Function(String op, List<Object?> args) answer;
  final List<(String, List<Object?>)> calls = [];

  @override
  Future<Object?> call(String op, [List<Object?> args = const []]) async {
    calls.add((op, args));
    return answer(op, args);
  }
}

void main() {
  group('statusName', () {
    test('maps every engine code the picture reader can answer', () {
      expect(DesktopQr.statusName(veOk), 'ok');
      expect(DesktopQr.statusName(veErrNoCode), 'noCode');
      expect(DesktopQr.statusName(veErrUnsupported), 'unsupported');
      expect(DesktopQr.statusName(veErrTooLarge), 'tooLarge');
      for (final rc in [veErrFailed, veErrNoMemory, veErrInvalidArg, veErrException, 999]) {
        expect(DesktopQr.statusName(rc), 'failed', reason: '$rc');
      }
    });

    test('the Dart code for "no QR code" is the one ve_engine.h defines (17)', () {
      expect(veErrNoCode, 17);
    });
  });

  group('decode', () {
    test('a path goes to the file op and an ok answer carries the text', () async {
      final pool = _ScriptedPool((op, args) => [veOk, 'otpauth://totp/A?secret=B']);
      final r = await DesktopQr(pool).decode({'path': '/home/me/shot.png'});
      expect(r, {'status': 'ok', 'text': 'otpauth://totp/A?secret=B'});
      // Compared field by field: a record holding a list is only `==` to another record holding the *same* list
      // object, so matching the whole record can never pass.
      expect(pool.calls.single.$1, 'qrDecodeFile');
      expect(pool.calls.single.$2, ['/home/me/shot.png']);
    });

    test('bytes go to the memory op', () async {
      final pool = _ScriptedPool((op, args) => [veOk, 'x']);
      final bytes = Uint8List.fromList([1, 2, 3]);
      await DesktopQr(pool).decode({'bytes': bytes});
      expect(pool.calls.single.$1, 'qrDecodeMem');
      expect(pool.calls.single.$2.single, bytes);
    });

    test('a failure answers its status and no text key', () async {
      final pool = _ScriptedPool((op, args) => [veErrNoCode, null]);
      final r = await DesktopQr(pool).decode({'path': '/p.png'});
      expect(r, {'status': 'noCode'});
    });

    test('neither a path nor bytes is an invalid argument and never reaches the engine', () async {
      final pool = _ScriptedPool((op, args) => [veOk, 'x']);
      for (final args in <Map<Object?, Object?>>[
        {},
        {'path': ''},
        {'bytes': Uint8List(0)},
        {'path': 3},
      ]) {
        await expectLater(
          DesktopQr(pool).decode(args),
          throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'INVALID_ARGUMENT')),
          reason: '$args',
        );
      }
      expect(pool.calls, isEmpty);
    });
  });

  group('isAvailable', () {
    test('asks the engine once and remembers a real answer', () async {
      final pool = _ScriptedPool((op, args) => true);
      final qr = DesktopQr(pool);
      expect(await qr.isAvailable(), isTrue);
      expect(await qr.isAvailable(), isTrue);
      expect(pool.calls.length, 1);
    });

    test('an engine built without QR answers false (and that is remembered too)', () async {
      final pool = _ScriptedPool((op, args) => false);
      final qr = DesktopQr(pool);
      expect(await qr.isAvailable(), isFalse);
      expect(await qr.isAvailable(), isFalse);
      expect(pool.calls.length, 1);
    });

    test('a pool that fails is "no" for now, and asked again next time', () async {
      var attempt = 0;
      final pool = _ScriptedPool((op, args) {
        if (attempt++ == 0) throw StateError('engine not up yet');
        return true;
      });
      final qr = DesktopQr(pool);
      expect(await qr.isAvailable(), isFalse);
      expect(await qr.isAvailable(), isTrue);
    });
  });
}
