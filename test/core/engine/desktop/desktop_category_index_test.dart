import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_category_index.dart';
import 'package:vaultexplorer/core/engine/desktop/engine_worker_pool.dart';
import 'package:vaultexplorer/core/engine/desktop/ve_native.dart';

/// Answers pool calls from a script instead of starting worker isolates (which need the native library).
class _ScriptedPool extends EngineWorkerPool {
  _ScriptedPool(this.answer);

  final FutureOr<Object?> Function(String op, List<Object?> args) answer;
  final List<(String, List<Object?>)> calls = [];

  @override
  Future<Object?> call(String op, [List<Object?> args = const []]) async {
    calls.add((op, args));
    return answer(op, args);
  }
}

List<Object?> _ok(List<String> lines, {bool truncated = false}) => [
      veOk,
      lines,
      [3, 0, truncated ? 1 : 0, lines.length],
    ];

void main() {
  late List<int> registered;
  late List<int> unregistered;
  late List<int> cancelled;

  DesktopCategoryIndex make(_ScriptedPool pool) => DesktopCategoryIndex(
        pool: pool,
        registerOp: registered.add,
        unregisterOp: unregistered.add,
        cancelOp: cancelled.add,
      );

  setUp(() {
    registered = [];
    unregistered = [];
    cancelled = [];
  });

  Map<Object?, Object?> args({
    String root = '/home/me',
    List<Object?> extensions = const ['jpg', 'png'],
    Object? limit = 50001,
    Map<Object?, Object?> extra = const {},
  }) =>
      {'rootPath': root, 'extensions': extensions, 'limit': limit, ...extra};

  group('query', () {
    test('hands the engine the root, the rules and a cancellable op, and returns the lines it gets', () async {
      final pool = _ScriptedPool((op, a) => _ok(['F|10|99|a.jpg', 'F|5|98|DCIM/b.png']));
      final answer = await make(pool).query(args(extra: {
        'prunedFolderNames': ['node_modules', 'cache'],
        'skippedFolderPaths': ['Android/data'],
        'respectNoMedia': false,
      }));

      expect(answer, {
        'entries': ['F|10|99|a.jpg', 'F|5|98|DCIM/b.png'],
        'truncated': false,
      });
      final (op, a) = pool.calls.single;
      expect(op, 'treeScan');
      expect(a[0], '/home/me');
      expect(a[1], ['jpg', 'png']);
      expect(a[2], ['node_modules', 'cache']);
      expect(a[3], ['Android/data']);
      expect(a[4], isTrue, reason: 'hidden names are always left out');
      expect(a[5], isFalse, reason: 'respectNoMedia as asked');
      expect(a[6], 50001);
      expect(a[7], 0);
      expect(a[8], 0);
      expect(a[9], registered.single, reason: 'the engine polls the op the host registered');
      expect(unregistered, registered);
    });

    test('respects .nomedia unless told not to, and takes the limit as given or 0', () async {
      final pool = _ScriptedPool((op, a) => _ok(const []));
      final qi = make(pool);
      await qi.query(args());
      await qi.query(args(limit: 'nope'));
      expect(pool.calls[0].$2[5], isTrue);
      expect(pool.calls[1].$2[6], 0);
    });

    test('says so when the scan stopped at a limit', () async {
      final pool = _ScriptedPool((op, a) => _ok(['F|1|1|a.jpg'], truncated: true));
      expect((await make(pool).query(args()))!['truncated'], isTrue);
    });

    test('an empty folder is an empty answer, not "cannot answer"', () async {
      final pool = _ScriptedPool((op, a) => _ok(const []));
      expect(await make(pool).query(args()), {'entries': <String>[], 'truncated': false});
    });

    test('any engine failure is null, which means "walk the folders instead"', () async {
      for (final rc in [veErrFailed, veErrCancelled, veErrInvalidArg, veErrNoMemory]) {
        final pool = _ScriptedPool((op, a) => [rc, const <String>[], const [0, 0, 0, 0]]);
        expect(await make(pool).query(args()), isNull, reason: '$rc');
      }
    });

    test('an op is unregistered even when the pool throws', () async {
      final pool = _ScriptedPool((op, a) => throw StateError('worker died'));
      await expectLater(make(pool).query(args()), throwsStateError);
      expect(registered.length, 1);
      expect(unregistered, registered);
    });

    test('a question with no root or no extensions never reaches the engine', () async {
      final pool = _ScriptedPool((op, a) => _ok(const []));
      final qi = make(pool);
      expect(await qi.query(args(root: '')), isNull);
      expect(await qi.query({'extensions': ['jpg'], 'limit': 5}), isNull);
      expect(await qi.query(args(extensions: const [])), isNull);
      expect(await qi.query(args(extensions: const [3, ''])), isNull);
      expect(pool.calls, isEmpty);
      expect(registered, isEmpty);
    });

    test('op ids are unique and well above the small ids the UI layers use', () async {
      final pool = _ScriptedPool((op, a) => _ok(const []));
      final qi = make(pool);
      for (var i = 0; i < 5; i++) {
        await qi.query(args(root: '/r$i'));
      }
      expect(registered.toSet().length, 5);
      expect(registered.every((id) => id >= 1 << 30 && id < 1 << 31), isTrue);
    });
  });

  group('a newer question for the same root', () {
    test('cancels the one still running; a different root is left alone', () async {
      final gate = Completer<Object?>();
      var n = 0;
      final pool = _ScriptedPool((op, a) {
        n++;
        return n == 1 ? gate.future : _ok(['F|1|1|new.jpg']);
      });
      final qi = make(pool);

      final first = qi.query(args(root: '/a'));
      await Future<void>.delayed(Duration.zero);
      final other = await qi.query(args(root: '/b'));
      expect(other, isNotNull);
      expect(cancelled, isEmpty, reason: 'another root is not superseded');

      final second = await qi.query(args(root: '/a'));
      expect(second!['entries'], ['F|1|1|new.jpg']);
      expect(cancelled, [registered.first], reason: 'the first scan of /a is cancelled through the op registry');

      // The engine answers the cancelled scan with veErrCancelled: null, and the finished one unregisters.
      gate.complete([veErrCancelled, const <String>[], const [0, 0, 0, 0]]);
      expect(await first, isNull);
      expect(unregistered.toSet(), registered.toSet());
    });

    test('a finished scan is forgotten, so the next one does not cancel a stale id', () async {
      final pool = _ScriptedPool((op, a) => _ok(const []));
      final qi = make(pool);
      await qi.query(args());
      await qi.query(args());
      expect(cancelled, isEmpty);
    });
  });

  group('splitWireLines', () {
    test('cuts NUL-terminated entries, whatever is in a name', () {
      final bytes = Uint8List.fromList(
        utf8.encode('F|1|2|a.jpg\u0000F|3|4|ünï/ça va|x;y.png\u0000F|5|6|日本/写真.jpg\u0000'),
      );
      expect(splitWireLines(bytes), ['F|1|2|a.jpg', 'F|3|4|ünï/ça va|x;y.png', 'F|5|6|日本/写真.jpg']);
    });

    test('nothing is nothing', () {
      expect(splitWireLines(Uint8List(0)), isEmpty);
    });

    test('a last entry without its terminator is kept', () {
      expect(splitWireLines(Uint8List.fromList(utf8.encode('F|1|2|a.jpg\u0000F|1|2|b.jpg'))), ['F|1|2|a.jpg', 'F|1|2|b.jpg']);
    });
  });
}
